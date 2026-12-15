# AGENTS.md

<!-- BEGIN common -->

## Common

### Shared conventions

- **Source of truth.** Live source, tests and executed results outrank dated
  prose. Follow the repository's planning entry point where it has one.
- **Design.** Keep primitives small, clear and composable. Put them in the
  owning layer; reuse across libraries and consumers. Prefer direct APIs and
  zero-cost abstractions where practical. Avoid parallel implementations.
  Generalize to simplify design or accommodate likely extensions without
  needless complexity.
- **Performance.** Prefer simple, intuitive high-performance designs. Take easy
  allocation, copy and dispatch wins where they matter. Otherwise choose the
  simplest correct design; optimize measured hot paths without compromising
  maintainability.
- **Batch substantial changes.** Assemble related work, including parallel
  contributions, before combined gates. Reuse tests and fixtures; select a few
  meaningful behavioral, numerical and lifetime regressions as applicable. Run
  narrow checks for concrete blockers or risks, not separate build, test,
  review, evidence or acceptance cycles per binding, reader, helper, layer or
  commit. After fixes, rerun affected coverage; repeat broad checks when
  warranted or required.
- **Don’t overengineer tests, checks, pins, or evidence.** Prefer simple, direct
  tests that exercise real behavior. Reuse existing end-to-end checks, fixtures,
  and results where they still apply. Add coverage for a concrete bug, changed
  behavior, or uncovered contract; don’t build new harnesses, fixture matrices,
  or per-helper proofs unless simpler checks can’t cover a real gap. Record what
  ran, what passed, what failed, and what remains unverified. Don’t create
  snapshots, hashes, pins, or receipts just to document progress; pin exact
  identities when correctness, reproducibility, or a fair comparison depends on
  them.
- **Artifact claims.** Verify actual outputs for the exact revision. Distinguish
  build, runtime, signing and deployment.
- **Product and organization namespaces.** Use the product name for its
  executables, packages, libraries, environment prefixes, service/unit names and
  product-owned system paths: `/etc/<product>`, `/run/<product>`,
  `/var/lib/<product>`, `/var/cache/<product>` as applicable. Do not prefix a
  product with the organization name. Use `abird` only for shared organization
  namespaces (including structured configuration such as
  `services.abird.<product>`) and actual organization-owned identities. Preserve
  versioned and durable identities unless their explicit migration is qualified.
- **XDG paths.** User-scoped config, data, cache and state use
  `$XDG_*_HOME/abird/<product>`, with an absolute XDG base or the appropriate
  absolute `HOME` fallback when unset/empty. System services use explicit
  product-owned system paths, not a synthetic user XDG hierarchy. No implicit
  legacy/alternate root or automatic migration; a bounded transition may bind
  existing durable state explicitly until a fenced migration is verified.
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
- **Writing.** Keep comments and docs succinct. Prefer symbols and fragments in
  comments unless explaining complex or design-level decisions or explicitly
  asked to elaborate. Prefer engineering-focused bullets over prose in docs.
- **Replies.** Short, direct, preferably bulleted. Avoid prose unless asked to
  explain. Be terse without dropping detail.
- **Git safety.** Commits are signed; never disable signing. Never push,
  force-push, tag, publish, deploy, or run destructive operations — history
  rewrite, `reset --hard`, branch deletion, or touching another agent's staged
  or uncommitted work — without explicit user confirmation for each action. A
  request to "commit" or "apply" is not authorization to push.

### Working material and commit hygiene

- **Do not commit generated evidence.** Logs, profiles, captures, dumps,
  comparison outputs, experiment exports, per-run manifests and hash receipts
  belong in ignored `.cache/` from creation. Remove them after the decision. A
  tool reading a generated candidate does not make it a source asset.
- Keep maintained code, selected product assets, original source/provenance and
  minimal reusable test fixtures with their normal source owners. Experiments
  take explicit input/output paths; builds and CI must not know plan phases,
  dated run directories or special exclusions for abandoned experiments.
- Update the owning README/TODO in place with current decisions, remaining work
  and brief relevant results. Git holds implementation history. Do not create
  checkpoint receipts, copied evidence inventories or executable pins merely to
  record progress. Functional content hashes and dependency locks remain part of
  their actual contracts.
- Before staging, inspect new files as well as the diff: distinguish maintained
  inputs from disposable outputs. A general request to commit completed work
  does not authorize adding diagnostics or intermediate artifacts. Stage only
  intended source, documentation and product assets; never force-add scratch.
- These rules govern older plans and shared templates. Do not reinterpret
  requests for continuity, verification or comprehensive context as permission
  to retain run output or create another evidence system.

### Worktrees and scratch

- Add linked worktrees only when isolation is needed and repository rules
  permit. Share immutable inputs and download caches; isolate writable outputs,
  generated projects, profiles, ports, device state and credentials.
- Scratch: gitignored `.cache/` in either checkout; short real temp paths only
  when necessary. Check host headroom. Budget 100 GB per repo across checkouts;
  measure free-space delta (`du` overcounts shared extents).
- Verify exact path, ownership and inactivity before cleanup; check for
  surviving processes and unexpected links. Preserve needed results and primary
  build outputs. Clear your disposable scratch at closeout even below budget.
  When retiring a handed-off worktree without unique work, remove its dedicated
  scratch/build tree under repo rules.
- Any agent may remove whole named `.cache/` trees idle >7 days after verifying
  path and inactivity (mtime alone isn't proof). Never prune individual files,
  `.cache/` itself or active, retained or project-managed state. If nothing is
  safe, stop adding scratch and report it.

### Common language and tooling

#### Linked builds

Where linked checkouts are permitted, enter the root development shell in the
checkout you build. Re-enter when switching checkouts. Use normal build commands
there. For scripts, `worktree exec -- COMMAND …` prepares the current checkout
automatically. `worktree prepare [checkout]` is optional.

Use Git’s worktree ID for managed outputs under
`<primary>/.cache/build/<git-id>/`. Keep primary defaults. No separate
registration, ownership tokens or command leases.

#### Store hygiene (Nix)

- **Tooling.** In trusted checkouts prefer pinned file entries where available
  (`nix develop -f dev.nix <shell>`). Even subflakes can acquire the enclosing
  tracked tree, including large assets, before package filesets apply. File
  entries may see untracked inputs.
- **Integration.** Use Git-aware CLI refs: `.#attr`, `/abs/repo#attr`,
  `git+file:///abs/repo` (pin `rev` for exact snapshots), or the flake's `self`
  in Nix. Keep lock updates explicit; use `--no-write-lock-file` for read-only
  flake automation.
- **Acquisition.** Never use CLI `path:` on live checkouts or pass them to
  `builtins.getFlake` (`"/abs/repo"`, `"path:/abs/repo"`, `(toString ./.)`). The
  path fetcher copies the entire tree, including ignored and generated files,
  even offline or in dry runs. Reserve `path:` for prepared inputs.
- **Retention.** Use `--no-link` when retaining nothing. No result links in
  build/cache directories; they pin store paths.

#### Rust

Prefer direct, composable APIs. Borrow when callers need not own data. Reuse
existing Rust types where suitable; favor static dispatch and zero-cost
abstractions where clear. Avoid needless indirection and allocations.

For repo-owned Cargo projects:

- **Primary.** Plain `cargo`, normal warm `target/`. Never set
  `CARGO_TARGET_DIR` or other build-dir overrides there. Never prune primary
  outputs to retire worktrees.
- **Linked.** Use repository tooling for isolated targets and seeding. Never
  share `CARGO_BUILD_BUILD_DIR` or override managed paths.
- **Manual fallback.** Only in linked worktrees without such tooling, set an
  absolute `CARGO_TARGET_DIR=<primary>/.cache/build/<worktree-id>/` under the
  primary, never the worktree. Relative paths resolve against CWD. The same
  filesystem enables reflinks from `<primary>/target`; one `.cache/` simplifies
  inspection and pruning.
- **Manual seeding.** Without a helper, seed matching registry `deps/`,
  `.fingerprint/` and `build/` entries together from the idle primary target,
  preserving relative paths with `cp --reflink=always -a`. Without reflink
  support, copy within the 100 GB budget or skip. Never seed workspace-crate
  fingerprints or `incremental/`, hardlink files or clone the whole target.
- **Reuse.** Maximize reuse. Cargo matches per unit: identical inputs are Fresh;
  others rebuild. Toolchain, profile, triple or feature differences only reduce
  reuse — seed anyway. An rlib without its fingerprint is never Fresh; `build/`
  outputs are what kache cannot cover.
- **Verification.** Check `fresh: true` in `cargo build --message-format=json`.
  Keep kache where configured. Don’t assume it’s active in every shell or that a
  reflink hits.

### Plans and parallel work

- Follow the [TODO spec](.agents/plans/README.md#todo-spec). Use
  `.agents/plans/TODO.md` for the index and `<plan>/TODO.md` for live work and
  verification. Only the coordinator reconciles shared plan state.

### Agent material

- Keep current repo-wide architecture, design, UX, contracts and runbooks in
  `.agents/docs/`. Keep useful working notes in `.agents/docs/notes/`, organized
  by subject or owner; promote durable conclusions into the owning doc.
- Keep plan-specific design, research and concise results in `.agents/plans/`.
  Put transient coordination, diagnostic scripts and run output in ignored
  `.cache/`; `.agents` is not a scratch or build-output directory.

### Archive consolidation

- `.agents/archive/` is the only archive root. Keep the archive tracked in Git.
  Consolidate only on explicit user request, not at closeout or on a schedule.
  Keep legacy paths readable until an authorized migration; do not add other
  archive roots.
- Verify the actual checklist, required gates and owning design before moving a
  plan. A Closed label or an accepted checkpoint is not proof of full
  completion. Do not archive an incomplete, blocked or paused plan without
  explicit user authorization for that plan. Keep current guidance and concise
  conclusions with the owner. Archive a completed checkpoint or superseded
  snapshot from unfinished work only if remaining scope stays visible with the
  live owner.
- Archive durable design, decisions and provenance, not raw run output. Use Git
  for previous implementations and experiment history.
- Use `.agents/archive/<year>-q<n>/{plans,docs,notes}/` (e.g. `2026-q4`). File
  by plan closure, document supersession or the events a note records, not by
  the move date. Create only populated buckets: `plans/` for plan records and
  standalone checkpoints, `docs/` for superseded standalone docs, and `notes/`
  for retired notes and handoffs.
- Preserve stable plan IDs, multi-file plan directories and exact verification
  details needed to support the conclusions. Update Closed index links and other
  references in the same change. When reopening an archived plan, restore it to
  the live layout and repair references.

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

Keep native C outputs checkout-local. Resolve separate Cargo targets for
Rust extension projects; generated Make rules and artifact lookup must
use the same paths.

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
