# Agentc engineering docs

These contracts describe `agentc` for maintainers. Keep them in sync with the
implementation. They are not part of the release artifacts.

- [Repository rules](../../AGENTS.md) — working agreement and gates
- [Planning spec](../plans/README.md) · [plan index](../plans/TODO.md)
- [October–December 2026 plan records](../archive/2026-q4/plans/) — P5 decisions
  and the checkpoints recorded under Closed in the index
- [P6 runtime plan](../plans/p6-runtime/README.md) — P6 decisions and open work

## Module contracts

- [Architecture](00-architecture.md) — constraints, component map, budget
- [Platform](10-platform.md) — platform and network layers
- [Core agent](20-core-agent.md) — loop, messages, tools, sessions, providers
- [Extensibility](30-extensibility.md) — MCP, C extension ABI, skills and
  prompts
- [TUI](40-tui.md) — terminal UI contracts
- [Build and test](50-build-and-test.md) — platforms, checks, release artifacts
- [RPC](60-rpc.md) — RPC v1 record layer (`--mode rpc`)
- [Protocol](61-protocol.md) — framed CBOR, serve/client, multi-session
- [SDK](70-sdk.md) — `libagentc`, archive composition, packaging
