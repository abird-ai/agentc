# AGENTS.md

<!-- BEGIN common -->

## Common

### Shared conventions

- **Source of truth.** Live source, tests and executed results outrank dated
  prose. Follow the repository's planning entry point where it has one.
- **Simple, reusable primitives.** Keep primitives small, clear, and composable.
  Put each in the layer that owns it and reuse it across libraries and
  consumers. Prefer direct APIs and abstractions that add no runtime cost where
  practical. Avoid parallel implementations; generalize when it simplifies the
  design or gives a likely extension a clean path without adding needless
  complexity.
- **Performance without maintenance debt.** Favor a simple, intuitive
  high-performance design when one exists. Take easy wins in allocations,
  copies, or dispatch where they matter. Otherwise choose the simplest correct
  design and optimize measured hot paths without making the rest harder to
  maintain.
- **Batch checks for substantial changes.** Assemble related changes, including
  parallel contributions, before running the combined gates. Use a small set of
  meaningful behavior, numerical, and lifetime regressions as applicable; reuse
  existing tests and fixtures. Run narrow checks during implementation for
  concrete blockers or risks, not a separate build, test, review, evidence, or
  acceptance cycle for every binding, reader, helper, layer, or commit. After
  fixes, rerun affected coverage; repeat broad checks when the change or a
  required gate calls for it.
- **Don’t overengineer tests, checks, pins, or evidence.** Prefer simple, direct
  tests that exercise real behavior. Reuse existing end-to-end checks, fixtures,
  and results where they still apply. Add coverage for a concrete bug, changed
  behavior, or uncovered contract; don’t build new harnesses, fixture matrices,
  or per-helper proofs unless simpler checks can’t cover a real gap. Record what
  ran, what passed, and what remains unverified. Don’t create snapshots, hashes,
  pins, or receipts just to document progress; pin exact identities when
  correctness, reproducibility, or a fair comparison depends on them.
- **XDG paths.** Where the project owns user config, data, cache or state,
  resolve it under `$XDG_*_HOME/abird/<project>` — an absolute XDG base, falling
  back to `HOME` when unset. No legacy or alternate root.
- **Shared `.gitignore`.** Keep shared blocks mechanical; place repo-specific
  entries after them.
- **Preserve other work.** Never revert or overwrite changes you did not make.
- **Owned changes only.** Commit only the paths you changed for the request.
  Before committing, inspect `git diff --cached --stat`; if it lists files you
  did not touch, stop and ask — unless the user explicitly asked you to include
  them.
- **Ownership.** Do not edit another owner's plan or worktree unless the user
  explicitly asks. Follow the repository's rules for reconciling shared plans.
- **Clean pushes.** Do not push from a dirty worktree unless the user explicitly
  asked to include those changes; otherwise commit/stash your own change first,
  or push from a clean temporary worktree.
- **Terse writing.** Keep code comments and docs succinct. Comments need not be
  full sentences; prefer symbols and fragments unless the user asked for an
  explanation or the topic is design-level or otherwise complex. Prefer bullets
  and engineering focus over prose in other docs.
- **Terse output.** Keep replies short and on point, preferably bulleted; avoid
  prose unless the user asked for an explanation. Be terse without dropping
  detail.
- **Git safety.** Commits are signed; never disable signing. Never push,
  force-push, tag, publish, deploy, or run destructive operations — history
  rewrite, `reset --hard`, branch deletion, or touching another agent's staged
  or uncommitted work — without explicit user confirmation for each action. A
  request to "commit" or "apply" is not authorization to push.

### Worktrees and scratch

- Add a linked worktree only when isolation is needed and repository rules allow
  it.
- Scratch: gitignored `.cache/` in either checkout; a short real temp path only
  when required. Budget 100 GB per repo across checkouts, check host headroom,
  and measure by free-space delta (`du` overcounts shared extents).
- Own your space: keep needed results, clear disposable scratch at closeout even
  below budget, and when retiring a handed-off worktree with no unique work
  delete its dedicated scratch/build tree under repo rules. Keep the primary
  checkout's normal build outputs.
- Any agent may delete a whole named `.cache/` tree idle >7 days after verifying
  path and inactivity (mtime alone isn't proof); never prune single files or
  `.cache/` itself, and leave active, retained or project-managed state. If
  nothing is safe, stop adding scratch and report it.

### Common language and tooling

#### Store hygiene (Nix)

- Refs: use `.#attr`, `/abs/repo#attr`, `git+file:///abs/repo` (pin `rev` for
  exact snapshots) or the flake's `self`. Never pass a live checkout to
  `builtins.getFlake` (`"/abs/repo"`, `"path:/abs/repo"`, `(toString ./.)`) or
  use CLI `path:` on one: the path fetcher copies the entire tree, including
  ignored files and generated output, even offline or in a dry run. Use `path:`
  only for prepared inputs and `--no-link` when nothing is retained. No result
  links inside build or cache directories: they pin store paths.

#### Rust

- Prefer direct, composable APIs. Borrow data when callers need not take
  ownership, reuse existing Rust types when they fit, and favor static dispatch
  and zero-cost abstractions where they keep the design clear. Avoid needless
  indirection and allocations.

When working on a repo-owned Cargo project:

- Primary checkout: plain `cargo` into its normal `target/`, kept warm. Never
  set `CARGO_TARGET_DIR` or any build-dir override there.
- Linked worktree only: an absolute
  `CARGO_TARGET_DIR=<primary>/.cache/build/<worktree-id>/` — under the primary
  checkout, never the worktree, so seeding reflinks against `<primary>/target`
  (same filesystem) and the repo keeps one `.cache` to inspect and prune; a
  relative value would resolve against the CWD. Use repo-specified tooling where
  it exists; never share `CARGO_BUILD_BUILD_DIR`. Maximize reuse, don't skip:
  seed the non-workspace (registry) `deps/`, `.fingerprint/` and `build/`
  entries from the primary `target/` with `cp --reflink=always -a` and preserved
  relative paths. Cargo matches per unit, so identical-input entries are Fresh
  and the rest rebuild — a different toolchain, profile, target triple or
  feature set only reduces reuse, so seed anyway; an rlib without its
  fingerprint is never Fresh, and `build/` outputs are what kache cannot cover.
  No reflink support → copy only within the 100 GB budget, or skip. Never seed
  workspace-crate fingerprints or `incremental/`, and never hardlink or clone
  the whole target. Verify reuse (`fresh:true` in
  `cargo build --message-format=json`); keep kache where configured and don't
  assume it is active in every shell or that a reflink hits.
- Never prune the primary `target/` to retire a worktree.

### Plans and parallel work

- Follow the [TODO spec](.agents/plans/README.md#todo-spec). Use
  `.agents/plans/TODO.md` for the index and `<plan>/TODO.md` for live work and
  verification. Only the coordinator reconciles shared plan state.

### Agent material

- Keep current repo-wide architecture, design, UX, contracts and runbooks in
  `.agents/docs/`. Keep useful working notes in `.agents/docs/notes/`, organized
  by subject or owner; promote durable conclusions into the owning doc.
- Keep plan-specific design, research and verification with the plan in
  `.agents/plans/`. Use `.agents/runs/` for scratch and coordination and
  `.agents/skills/` for reusable agent instructions. Create optional directories
  only when needed; do not sweep runs or skills into the archive.

### Archive consolidation

- `.agents/archive/` is the only archive root. Keep the archive tracked in Git.
  Consolidate only on explicit user request, not at closeout or on a schedule.
  Keep legacy paths readable until an authorized migration; do not add other
  archive roots.
- Verify the actual checklist, required gates and owning design before moving a
  plan. A Closed label or an accepted checkpoint is not proof of full
  completion. Do not archive an incomplete, blocked or paused plan without
  explicit user authorization for that plan. Keep current guidance and evidence
  with its owner. Archive a completed checkpoint or superseded snapshot from
  unfinished work only when the remaining scope stays visible with the live
  owner.
- Use `.agents/archive/<year>-q<n>/{plans,docs,notes}/` (e.g. `2026-q4`). File
  by plan closure, document supersession or the events a note records, not by
  the move date. Create only populated buckets: `plans/` for plan records and
  standalone checkpoints, `docs/` for superseded standalone docs, and `notes/`
  for retired notes and handoffs.
- Preserve stable plan IDs, multi-file plan directories, provenance and exact
  verification. Update Closed index links and other references in the same
  change. When reopening an archived plan, restore it to the live layout and
  repair references.

<!-- END common -->

<!-- BEGIN repo-specific -->

## Repository

`agentc` is a freestanding C23 coding agent. No libc, no runtime, static
binaries. See the [architecture and module contracts](.agents/docs/README.md).
Public interfaces are in `include/`. Run commands from the repository root.

`agentc` takes heavy design inspiration from
[pi](https://github.com/earendil-works/pi) (MIT, © Mario Zechner). The design
record notes where an idea comes from pi and where we deliberately diverge;
treat pi as the reference UX and extension model, not as a code source.

- **XDG project:** `abird/agentc`.

### Repository language and tooling

The core is freestanding C23. The shared Cargo rules apply only to the Rust
extension wrapper and examples (`crates/agentc-ext`, `extensions/rust_echo`);
they are not required for the C-only build.

#### Build and test

```sh
make                   # release binary -> build/agentc (Linux or macOS host)
make test              # test binaries  -> build/test/<name>
make check             # test + ./tests/run.sh (offline golden suite + extensions)
make debug             # unoptimized binary -> build/agentc-debug
make windows           # Windows x86-64 cross build -> build/agentc.exe (LLVM on PATH)
make windows WIN_ARCH=arm64     # ... or Windows ARM64
make release PLATFORM=mac CC='clang --target=arm64-apple-darwin -isysroot $SDK -fuse-ld=lld' \
     OUT=build/agentc-macos-arm64   # macOS cross build (Apple SDK; nix does this)
make win-tests         # Windows golden tests -> build/test/<name>.exe
make wine-check        # Windows golden suite under Wine (Linux; real cmd.exe)
nix build .#release-all  # linux x86-64/aarch64/riscv64, windows x86-64/aarch64,
                         # macos arm64/x86-64 + universal
make live-net          # live HTTP/SSE/TLS client -> build/net_live
make ext-pipeline      # C + Rust extension harness -> build/ext_harness
make release-exts      # release with extensions/manifest.json linked in
make bench             # startup, RSS, binary size
make install PREFIX=~/.local
make dist              # release tarball + sha256 -> dist/

./build/agentc             # interactive TUI; always the alternate screen
                            # (the inline/scrollback renderers were removed)

./tests/run.sh         # golden-file suite (offline, deterministic)
./tests/e2e.sh         # mock provider: round-trip, --continue, pty TUI
./tests/net.sh         # live loopback HTTP/SSE/TLS
./tests/mcp.sh         # stdio MCP against a python mock
./tests/ext.sh         # C + Rust extension examples
sh tests/run-built.sh  # golden suite for prebuilt test binaries (macOS)
```

Always run `make check` (or `./tests/run.sh`) before committing; it must stay
green. Before a commit that touches providers or the TUI also run
`./tests/e2e.sh` (mock provider, pty TUI, onboarding) — it needs no network.

### Hard rules

- Freestanding only: `<stddef.h> <stdint.h> <stdbool.h> <stdarg.h>` are the only
  permitted includes. No stdio/stdlib/string/unistd. The contracts are
  `agentc.h`, `plat.h`, `net.h`, `wire.h`, `agent.h`, `session.h`, `config.h`,
  `oauth.h`, `mcp.h`, `ext.h` and `agentc_ext.h`; extend them by appending,
  never by editing existing fields or signatures.
- The TUI status line is a provider-built segment list (`include/status.h`): the
  built-ins (`src/core/status_builtin.c`) and extensions both register through
  the status table (`agentc_status_register()`, reached from
  `host->add_status`). Never add a private path into `comp_footer()`.
- Errors are negative linux errno values; 0/positive means success.
- Memory: `agentc_alloc`/`agentc_realloc`/`agentc_free` (zeroed allocations).
  Long-lived structures document ownership in a comment. The compiler may emit
  calls to `memcpy/memmove/memset/memcmp`; they are provided by
  `src/base/str.c`.
- Core code calls only Layer 0 (`plat.h`) and Layer 1 (`net.h`) — never an OS
  API directly. Platform code lives in `src/plat/<os>/` and `src/net/<os>/`.
- No stdout/stderr writes except through `agentc_out*`/`agentc_log*`.
- One module per file, header comments explain the contract, golden tests for
  every parser or formatter.
- Providers are data, not code paths: a new OpenAI-compatible endpoint is a
  preset entry in `src/app/setup.c` plus an env-var row in `src/core/auth.c`.
  Model lists are discovered at runtime (`src/core/discover.c`) into the dynamic
  registry in `src/prov/models.c`; keep the built-in catalog small.
- `grep`/`find`/`ls` keep one name and one JSON schema; the backend (external
  `rg`/`fd`/POSIX vs the built-in implementations) is selected once at startup
  through `src/core/tools/engine.{c,h}` and is invisible to the model.

### Layout

```text
AGENTS.md  agent entry point
.agents/   design/ (current-state contracts) ·
            plans/ (README.md + TODO.md index + per-plan TODO.md) ·
            runs/ (in-flight agent TODOs only)
include/    agentc.h base · plat.h Layer 0 · net.h Layer 1 · wire.h HTTP/SSE · agent.h core
src/base/   allocator, buffers, strings, fmt, log, json, glob, out, deadline
src/plat/   linux/ · mac/ · win/   (one implementation per OS)
src/net/    linux/ sockets+dns+tls_shim · mock.c replay backend for tests
src/wire/   url, http, sse, jsonw
src/core/   messages, prompt, agent loop, tools/ (incl. engine), discover, auth
src/prov/   anthropic, openai (+ ollama/presets), codex, google, models
src/app/    main.c (modes, CLI) · setup.c (providers, discovery, onboarding) ·
            mode.c (shared mode setup: agent/session, JSONL events, rebuild)
src/tui/    terminal renderer, input, editor, streaming transcript, tool cards
src/ext/    extension registry, MCP client, dynamic loader (macOS/Windows)
tests/      *.c + data/*.expected golden files, e2e/net/mcp/ext shells
third_party/ vendored mbedTLS 3.6.2 + CA bundle
crates/     agentc-ext, the Rust wrapper over the C extension ABI
extensions/ C + Rust example extensions and their manifest
tools/      generators (assets, catalog, extension registry) and benchmarks
```

### Architecture seams

One line each; details live in the headers and the architecture docs above.

- Per-document JSON arenas: `AgcJsonArena` + `agentc_json_parse_in`; the default
  arena `agentc_json_parse()` remains for simple callers.
- Tool v2: `ud/timeout_ms/run/start/step` plus the bounded driver in
  `src/core/tools/jobs.h`; the engine layer (`src/core/tools/engine.h`) selects
  the external or built-in runner per tool.
- Typed event hub `src/core/events.h`: per-agent primary + subscribers + a
  global quiet gate that also silences the extension bridge.
- Provider registry `src/prov/provider.h`: one descriptor row per provider, plus
  dynamic rows added through the extension ABI.
- Session durability: one append choke point, `os_ftruncate` rollback, newer
  version refusal, compaction replay, arguments stored as a JSON string.
- Platform: `os_spawn_group` / group kill and bounded non-blocking reaps.
- Wire: `AgcJsonW.ascii` (opt-in `\uXXXX` output) and MCP line/schema caps.
- `src/base/out.{h,c}` is the single terminal-safe output choke point;
  `src/base/glob.c` is the bounded iterative matcher.
- `src/app/mode.{h,c}` is the shared setup for print/TUI/JSON/RPC front ends.

### Worktree coordination

Agents may work in git worktrees (`../agentc-<topic>` branches) with disjoint
file ownership and merge at agreed gates. Never edit files another stream owns;
if you need a contract change, append to the header in your branch and note it
in your report. Do not create `evidence/` or `contracts/` for plans.

<!-- END repo-specific -->
