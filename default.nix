{
  lib,
  rustPlatform,
  pkg-config,
  openssl,
  vscode-utils,
  installShellFiles,
  stdenv,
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
  # Just fetch the existing builds which are sent to the VS Marketplace
  goboscript-vscode = vscode-utils.buildVscodeMarketplaceExtension {
    mktplcRef = {
      name = "goboscript";
      publisher = "aspizu";
      version = "1.0.3";
      hash = "sha256-myVGhoighWMktD78qHTTs/t0dU0S68xX0aWbWiFEtqs=";
    };
  };
}
