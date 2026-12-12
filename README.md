# RosterTrac plugin

Put your fantasy football leagues inside your AI assistant. RosterTrac connects your MyFantasyLeague (MFL), Sleeper, ESPN (public leagues), and Fantrax teams, so you can ask about your actual rosters instead of pasting them into chat. It's built for dynasty, keeper, redraft, IDP, and salary-cap leagues.

This plugin packages:

- **The RosterTrac MCP server** (`https://www.rostertrac.com/api/mcp`). It's read-only and signs in with your RosterTrac account through OAuth. You don't need an API key.
- **Two skills:**
  - `weekly-lineup-check`: flags injured, out, and on-bye starters plus empty slots, then recommends swaps using league-scored projections, snap share, and news.
  - `dynasty-trade-review`: values both sides of a trade in your league's scoring, checks fantasy cap room in contract leagues, and gives a verdict: Accept, Decline, or Counter.

## Tools

| Tool | What it does |
|---|---|
| `my_leagues_and_teams` | Your synced leagues and teams, with scoring settings |
| `my_lineup` | Live lineup from the host site: starters, bench, IR, taxi, injury and bye flags |
| `start_sit` | Compares one or two players: league-scored projection, last 4 weeks, snap share, matchup, news |
| `trade_value` | Dynasty trade evaluation using RosterTrac values and your league's settings |
| `my_league_contracts` | Fantasy salaries, contract years, and cap room |
| `league_player` | Which franchise in your league rosters a player |
| `rankings` | Offense and IDP dynasty rankings |
| `player_news` | Latest news, videos, podcasts, and X mentions for a player |

## Install

Setup steps for every supported app are at **[rostertrac.com/ai](https://www.rostertrac.com/ai)**.

- **Claude / Claude Code:** add RosterTrac from the Claude directory, or install this plugin.
- **Cursor and Grok Bot:** install RosterTrac from the plugin marketplace, then connect your account when asked.
- **Grok Build:** run `/plugin` and search for "rostertrac".
- **Hermes Agent:** `hermes plugins install rostertrac`, then `hermes plugins enable rostertrac`. The root `plugin.json` + `mcp.json` + `skills/` form a Portable Agent Plugins v1 package; Hermes opens RosterTrac's sign-in in your browser the first time a tool runs.
- **Any MCP client:** add `https://www.rostertrac.com/api/mcp` as a remote (Streamable HTTP) server with OAuth.

You need a RosterTrac account on Roster Power with at least one synced league. The first time a tool runs, you sign in and approve access.

## Example prompts

- "Check my lineups for this week across all my teams."
- "Should I start Bijan Robinson or Saquon Barkley in my primary league?"
- "I'm being offered a 2027 1st and Jaylen Waddle for Ja'Marr Chase in Moneyball Heroes. Should I do it?"
- "How much cap room do I have, and who's on my books for 2027?"

## Network endpoints and credentials

- **Network:** the plugin connects to one endpoint, `https://www.rostertrac.com/api/mcp` (remote MCP over Streamable HTTP). It ships no scripts, hooks, binaries or local servers.
- **Credentials:** none are stored in the plugin. The first time a tool runs, your app opens RosterTrac's OAuth sign-in and keeps and refreshes the resulting token (in Hermes, under its own MCP token store). No telemetry, background process or self-update code. Every tool is read-only and limited to your own leagues.

## Privacy and support

RosterTrac only reads the signed-in member's own leagues, and every tool is read-only. Privacy policy: https://www.rostertrac.com/privacy. Support: contact@rostertrac.com.

## License

MIT © Mijiaco LLC

Full tool reference (inputs, outputs, read/write classes, errors, rate limits): [TOOLS.md](TOOLS.md).
