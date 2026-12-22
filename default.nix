{
  lib,
  esbuild,
  rustPlatform,
  pkg-config,
  openssl,
  vsce,
  fetchPnpmDeps,
  vscode-utils,
  installShellFiles,
  stdenv,
  stdenvNoCC,
  buildNpmPackage,
  nodejs,
  pnpmConfigHook,
  pnpmBuildHook,
  pnpm,
  callPackage,
}: let
  inherit (builtins.fromTOML (builtins.readFile ./Cargo.toml)) package;
  pnpmOffline = callPackage ./pnpm-offline.nix {};
  tracked = lib.fileset.gitTracked ./.;
in rec {
  default = goboscript;
  goboscript = rustPlatform.buildRustPackage {
    pname = package.name;
    inherit (package) version;

    src = ./.;

    cargoLock.lockFile = ./Cargo.lock;

    nativeBuildInputs = [pkg-config installShellFiles];
    buildInputs = [openssl];
    postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
      installShellCompletion --cmd goboscript \
        --bash <($out/bin/goboscript completions bash) \
        --fish <($out/bin/goboscript completions fish) \
        --nushell <($out/bin/goboscript completions nushell) \
        --zsh <($out/bin/goboscript completions zsh)
    '';

    meta = {
      description = "goboscript is the Scratch compiler";
      homepage = "https://github.com/aspizu/goboscript";
      license = lib.licenses.mit;
    };
  };

  goboscript-vscode = let
    src = ./.;
    package = builtins.fromJSON (builtins.readFile ./editors/code/package.json);

    # Only the files that decide the dependencies, so that editing source code
    # does not compute the list again.
    manifests = lib.fileset.toSource {
      root = ./.;
      fileset = lib.fileset.intersection tracked (lib.fileset.unions [
        ./pnpm-lock.yaml
        (lib.fileset.maybeMissing ./pnpm-workspace.yaml)
        (lib.fileset.maybeMissing ./.npmrc)
        (lib.fileset.fileFilter (file: file.name == "package.json") ./.)
      ]);
    };

    tarballs = pnpmOffline.tarballs (pnpmOffline.sbom manifests);
  in
    stdenvNoCC.mkDerivation (finalAttrs: {
      name = "goboscript-${finalAttrs.version}.vsix";
      pname = "goboscript-vsix";
      inherit (package) version;
      inherit src;
      nativeBuildInputs = [
        nodejs
        pnpm
        vsce
        pnpmConfigHook
        pnpmBuildHook
        pnpm # At least required by pnpmConfigHook and pnpmBuildHook, if not other (custom) phases
      ];

      pnpmDeps = fetchPnpmDeps {
        inherit (finalAttrs) pname version src;
        inherit pnpm;
        fetcherVersion = 5;
        hash = "";
      };

      buildPhase = ''
        runHook preBuild

        cd editors/code
        echo "running pkg"

        pnpm run compile

        echo "DONE"
        ls -la

        runHook postBuild
      '';
      installPhase = ''
        runHook preInstall
        cp *.vsix $out
        runHook postInstall
      '';
    });

  # stdenv.mkDerivation {
  #   name = "app";
  #   src = lib.fileset.toSource {
  #     root = ./.;
  #     fileset = tracked;
  #   };
  #   nativeBuildInputs = [pnpm nodejs];
  #
  #   configurePhase = ''
  #     export HOME=$TMPDIR/home
  #     export pnpm_config_pm_on_fail=ignore
  #     cp --recursive --dereference ${tarballs} $TMPDIR/tarballs
  #     cd editors/code
  #     pnpm store add $TMPDIR/tarballs/*
  #     pnpm install --offline --frozen-lockfile --trust-lockfile
  #   '';
  #
  #   buildPhase = ''
  #     pnpm run package --help
  #   '';
  #
  #   installPhase = ''
  #     cp --recursive dist $out
  #   '';
  # };

  # stdenvNoCC.mkDerivation (finalAttrs: {
  #   name = "goboscript-${finalAttrs.version}.vsix";
  #   pname = "goboscript-vsix";
  #   inherit (package) version;
  #   inherit src;
  #   nativeBuildInputs = [
  #     nodejs
  #     pnpm
  #     vsce
  #   ];
  #
  #   outputHashAlgo = "sha256";
  #   outputHashMode = "recursive";
  #   outputHash = "";
  #   buildPhase = ''
  #     runHook preBuild
  #
  #     cd editors/code
  #     echo "running pkg"
  #     mkdir $(pwd)/hm
  #     export HOME=hm
  #
  #     pnpm run compile
  #     # pnpm run package --skip-license
  #
  #     echo "DONE"
  #     ls -la
  #
  #     runHook postBuild
  #   '';
  #   installPhase = ''
  #     runHook preInstall
  #     cp *.vsix $out
  #     runHook postInstall
  #   '';
  # });
  # vscode-utils.buildVscodeExtension {
  #   pname = package.name;
  #   inherit (package) version;
  #   inherit src;
  #                 vscodeExtPublisher = "";
  #     vscodeExtName = "";
  #     vscodeExtUniqueId = "";
  #
  #
  #   meta = {
  #     inherit (package) homepage description;
  #     license = lib.licenses.mit;
  #   };
  # };
}
