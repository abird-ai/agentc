{pkgs}: let
  policy.cargo = {
    sdk = "crates/agentc-ext";
    rust-echo = "extensions/rust_echo";
  };
  inherit (pkgs) lib;
  runtime = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [./main.py ./cargo.py];
  };
  tool = pkgs.writeShellApplication {
    name = "worktree";
    meta = {
      mainProgram = "worktree";
      description = "Prepare worktree build directories and run commands with isolated targets";
    };
    runtimeInputs = [pkgs.gitMinimal pkgs.coreutils];
    text = ''
      exec ${pkgs.python3}/bin/python3 -EB ${runtime}/main.py ${lib.escapeShellArg (builtins.toJSON policy)} "$@"
    '';
    passthru.shellHook = ''
      WORKTREE_BUILD_DIR="$(${pkgs.lib.getExe tool} prepare)" || exit $?
      unset CARGO_TARGET_DIR CARGO_BUILD_TARGET_DIR CARGO_BUILD_BUILD_DIR
      if [ -n "$WORKTREE_BUILD_DIR" ]; then
        export WORKTREE_BUILD_DIR
      else
        unset WORKTREE_BUILD_DIR
      fi
    '';
  };
in
  tool
