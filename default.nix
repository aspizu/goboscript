{
  lib,
  rustPlatform,
  pkg-config,
  openssl,
  vsce,
  fetchPnpmDeps,
  vscode-utils,
  installShellFiles,
  stdenv,
  stdenvNoCC,
  nodejs,
  pnpmConfigHook,
  pnpmBuildHook,
  pnpm,
}: let
  inherit (builtins.fromTOML (builtins.readFile ./Cargo.toml)) package;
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
    package = builtins.fromJSON (builtins.readFile ./editors/code/package.json);
  in
    vscode-utils.buildVscodeExtension (finalAttrs: {
      pname = package.name;
      inherit (package) version;
      vscodeExtPublisher = "aspziu";
      vscodeExtName = "goboscript";
      vscodeExtUniqueId = "${finalAttrs.vscodeExtPublisher}.${finalAttrs.vscodeExtName}";
      src = stdenvNoCC.mkDerivation (finalAttrs: {
        name = "goboscript-${finalAttrs.version}.vsix";
        pname = "goboscript-vsix";
        inherit (package) version;
        src = ./.;
        nativeBuildInputs = [
          nodejs
          pnpmConfigHook
          pnpmBuildHook
          pnpm
        ];

        pnpmDeps = fetchPnpmDeps {
          # NOTE: these take a lot of time (~10 mins) to fetch!
          inherit (finalAttrs) pname version src;
          inherit pnpm;
          fetcherVersion = 5;
          hash = "sha256-HTqtGr9fjZ8joXJDtU5/FKgsmY/j/HcpDpGl4tfv6q0=";
        };

        buildPhase = ''
          runHook preBuild
          cd editors/code
          pnpm run package --skip-license --out $out
          runHook postBuild
        '';
        dontInstall = true;
      });
      meta = {
        inherit (package) description;
        homepage = "https://github.com/aspizu/goboscript";
        license = lib.licenses.mit;
      };
    });
}
