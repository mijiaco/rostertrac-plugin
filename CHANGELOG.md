# Changelog

## 1.0.2 (2026-12-11)

- Root `plugin.json` and `mcp.json` (Agent Plugins v1) so Hermes Agent can install the package; README install steps for Hermes.
- `TOOLS.md` tool reference; AI assistants require Roster Power.

## 1.0.1 (2026-12-11)

- `dynasty-trade-review`: RosterTrac now prices draft picks by slot (1.01 > 1.06 > 1.12), so the skill passes the pick number straight to `trade_value` instead of doing its own sliding-scale math.
- `dynasty-trade-review`: MyFantasyLeague cap room now follows each league's cap rules (per-team caps, partial IR/taxi salaries, dead money).

## 1.0.0 (2026-12-09)

- First release: RosterTrac MCP server (OAuth) plus two skills, `weekly-lineup-check` and `dynasty-trade-review`.
