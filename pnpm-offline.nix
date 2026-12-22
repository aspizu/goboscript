{
  lib,
  fetchurl,
  linkFarm,
  runCommand,
  pnpm,
}: rec {
  # The list of tarballs the lockfile in `src` pins. `src` needs
  # pnpm-lock.yaml, each project's package.json, and the files pnpm reads
  # its settings from.
  sbom = src:
    runCommand "pnpm-sbom.json" {nativeBuildInputs = [pnpm];} ''
      export HOME=$TMPDIR
      export pnpm_config_pm_on_fail=ignore
      cd ${src}
      pnpm sbom --sbom-format cyclonedx --lockfile-only > $out
    '';

  # A directory of the tarballs that list names, each named by its hash.
  tarballs = sbomFile: let
    # The lockfile pins a sha1 for a package published before npm recorded
    # a sha512.
    algorithms = {
      "SHA-512" = "sha512";
      "SHA-1" = "sha1";
    };
    hashOf = reference:
      lib.findFirst (hash: algorithms ? ${hash.alg}) null (reference.hashes or []);
    components = (lib.importJSON sbomFile).components;
    distributions =
      lib.concatMap
      (component:
        lib.filter
        (reference: reference.type == "distribution" && hashOf reference != null)
        (component.externalReferences or []))
      components;
  in
    linkFarm "pnpm-tarballs" (lib.listToAttrs (map
      (distribution: let
        hash = hashOf distribution;
      in {
        name = "${hash.content}.tgz";
        value = fetchurl {
          inherit (distribution) url;
          ${algorithms.${hash.alg}} = hash.content;
        };
      })
      distributions));
}
