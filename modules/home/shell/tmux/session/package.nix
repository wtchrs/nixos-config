{
  lib,
  buildGoModule,
  makeWrapper,
  tmux,
  fzf,
}:

buildGoModule {
  pname = "tms";
  version = "0.1.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./go.mod
      ./go.sum
      ./manager/app.go
      ./manager/main.go
      ./preview/main.go
      ./preview/main_test.go
    ];
  };

  vendorHash = "sha256-tu7F1okmXaT/VsO5heKRLV3bczPjBJJo1ML2hYou2EE=";
  subPackages = [ "manager" ];
  nativeBuildInputs = [ makeWrapper ];

  # subPackages limits the default checkPhase to manager, so test every package.
  checkPhase = ''
    runHook preCheck
    go test ./...
    runHook postCheck
  '';

  postInstall = ''
    mv "$out/bin/manager" "$out/bin/tms"
    wrapProgram "$out/bin/tms" \
      --prefix PATH : ${
        lib.makeBinPath [
          tmux
          fzf
        ]
      }
  '';

  meta = {
    description = "Select or create tmux sessions with fzf";
    mainProgram = "tms";
  };
}
