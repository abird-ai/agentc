{lib}: let
  fs = lib.fileset;
  # Make discovers source files recursively; don't admit nested outputs.
  filesUnder = dir: suffixes:
    fs.fromSource (lib.cleanSourceWith {
      src = dir;
      filter = path: type: let
        name = baseNameOf path;
      in
        if type == "directory"
        then
          !(lib.hasPrefix "." name
            || lib.hasPrefix "result-" name
            || lib.elem name [
              "build"
              "dist"
              "node_modules"
              "result"
              "target"
              "tmp"
              "worktrees"
              "__pycache__"
            ])
        else type == "regular" && lib.any (suffix: lib.hasSuffix suffix name) suffixes;
    });
  build = fs.unions [
    ../Makefile
    ../VERSION
    (filesUnder ../src [".c" ".h" ".def"])
    (filesUnder ../include [".h"])

    # Freestanding TLS, source list and embedded trust roots.
    ../tools/mbedtls-sources.txt
    ../third_party/cacert.pem
    ../third_party/mbedtls_glue.c
    ../third_party/mbedtls_shim.c
    ../third_party/mbedtls_agentc_config.h
    ../third_party/mbedtls/LICENSE
    (filesUnder ../third_party/freestanding [".h"])
    (filesUnder ../third_party/mbedtls/include [".h"])
    (filesUnder ../third_party/mbedtls/library [".c" ".h"])

    # The registry validates the extension inputs even without Cargo.
    ../tools/gen-exts.py
    ../extensions/manifest.json
    (filesUnder ../extensions [".c" ".h" ".rs"])
    (filesUnder ../crates [".rs"])
    ../extensions/rust_echo/Cargo.toml
    ../extensions/rust_echo/Cargo.lock
    ../crates/agentc-ext/Cargo.toml
    ../crates/agentc-ext/Cargo.lock

    # make dist archive contents.
    ../LICENSE
    ../README.md
    ../THIRD_PARTY.md
    ../docs/assets/quickstart.svg

    # Optional Make binaries and SDK link inputs.
    ../tools/agentc-client.c
    ../tools/measure.c
    ../tools/libagentc.map
  ];
in {
  build = build;
  check = fs.unions [
    build
    ../.clang-tidy
    (filesUnder ../tests [".c" ".h" ".sh" ".py" ".ps1" ".expected" ".mock"])
    ../examples/embed.c
    ../tools/check-lib.sh
  ];
}
