# File-name checks only; no build or file contents needed.
{
  lib,
  files,
}: let
  relative = path: lib.removePrefix "${toString ../.}/" (toString path);
  paths = lib.mapAttrs (_: set: map relative (lib.fileset.toList set)) files;
  contains = selected: lib.all (path: lib.elem path selected);
  output = path:
    builtins.match "(.*/)?(build|target|dist|tmp|node_modules|[.]cache|[.]direnv|worktrees|result(-[^/]*)?|__pycache__)/.*" path != null;
in
  assert lib.assertMsg (contains paths.build [
    "Makefile"
    "src/plat/linux/boot.c"
    "src/plat/mac/boot.c"
    "src/win/kernel32.def"
    "third_party/cacert.pem"
    "third_party/mbedtls/include/mbedtls/ssl.h"
    "tools/mbedtls-sources.txt"
    "tools/gen-exts.py"
    "extensions/manifest.json"
    "extensions/rust_echo/Cargo.toml"
    "docs/assets/quickstart.svg"
  ]) "agentc: missing Make build inputs";
  assert lib.assertMsg (contains paths.check [
    ".clang-tidy"
    "tests/run.sh"
    "tests/fixtures/helper_probe.c"
    "tests/data/provider_google.mock"
    "tests/data/embed.expected"
  ]) "agentc: missing Make check inputs";
  assert lib.assertMsg (!(lib.any (lib.hasPrefix "tests/") paths.build)) "agentc: test file in build source";
  assert lib.assertMsg (!(lib.any output paths.check)) "agentc: output in Make source"; true
