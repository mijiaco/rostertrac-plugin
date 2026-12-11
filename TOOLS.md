# RosterTrac MCP server: tool reference

RosterTrac connects an AI assistant to a member's own fantasy football leagues. Every tool
is **read-only**: none of them change lineups, make trades, edit lists, move money, or send
messages. No tool is a write or a sensitive write.

## Setup

| | |
|---|---|
| Endpoint | `https://www.rostertrac.com/api/mcp` |
| Transport | Streamable HTTP (MCP) |
| Authentication | OAuth 2.1 with PKCE. Authorization server: `https://clerk.rostertrac.com` (authorize `/oauth/authorize`, token `/oauth/token`, userinfo `/oauth/userinfo`). Discovery: `https://www.rostertrac.com/.well-known/oauth-protected-resource` |
| Scopes | `openid profile email offline_access` |
| Account requirement | A RosterTrac account on Roster Pro or Roster Power, with at least one league synced from MyFantasyLeague, Sleeper, ESPN (public leagues) or Fantrax, or a manual player list |
| Regions | No regional restrictions. Data covers the NFL. |
| User guide | https://www.rostertrac.com/ai |

Sign-in happens on RosterTrac's own page; the assistant never sees the member's password.
Each request is scoped to the signed-in member. A member can never read another
RosterTrac member's lists or manual teams.

## Tools

All tools return one text content item holding compact JSON.

| Tool | Class | What it returns | Inputs |
|---|---|---|---|
| `my_leagues_and_teams` | Read | The member's synced leagues and manual lists: platform, platform league id, team name, league name, last sync time, a scoring summary, and which one is starred (`primary`) | none |
| `my_lineup` | Read | This week's lineup read live from the league host: starters, bench, IR and taxi, with injury and bye flags and the current NFL week | `league_id` (string) |
| `my_league_contracts` | Read | Fantasy salaries, contract years, salary spent, salary cap and cap room for the member's own team. MyFantasyLeague cap math follows the league's rules (per-team caps, partial IR/taxi salaries, salary adjustments) | `league_id` (string) |
| `league_player` | Read | Which team in the member's league rosters a player, with that player's fantasy contract and roster status | `league_id` (string), `player` (string) |
| `player_news` | Read | Recent news, curated videos, podcast mentions and X mentions for one player | `player_lookup_key` (string) |
| `trade_value` | Read | Dynasty value for each side of a proposed trade in that league's scoring (draft picks priced by slot), the totals, which side it favors, and a fairness rating. It evaluates a trade; it does not propose or make one | `league_id` (string), `give` and `receive` (arrays of `{name, kind?, position?, team?, salary?, contractYears?}`) |
| `start_sit` | Read | For one or two players: league-scored positional rank, last four weeks, snap share, this week's projection, injury, next opponent and news | `league_id` (string), `players` (array of 1–2 strings) |
| `rankings` | Read | Offense or IDP dynasty rankings, optionally by position | `side` (`offense` or `idp`), `position` (optional), `limit` (1–80, default 25) |

`league_id` accepts the id from `my_leagues_and_teams`, a team name, a league name, or
`"primary"` for the member's starred team. Player inputs accept names, common nicknames,
initials and small typos.

Every tool carries MCP annotations `readOnlyHint: true`, `destructiveHint: false`,
`idempotentHint: true`, `openWorldHint: false`.

The server also offers four prompts: a weekly start/sit check, a trade review, a contracts
and cap summary, and a player update.

## Side effects

None. Tools read RosterTrac's database and, for live data, the member's league host
(MyFantasyLeague, Sleeper, ESPN public leagues, Fantrax) using that host's public league
feeds. RosterTrac logs each tool call (tool name, result, duration and, for incomplete
lookups, the player searched) for rate limiting and quality checks. It never receives the
conversation itself.

## Status and errors

| Case | HTTP / result | Message |
|---|---|---|
| Missing or expired token | 401 with `WWW-Authenticate` pointing to the resource metadata | Sign in again |
| Account not on a plan that includes AI assistants | Tool error | "This RosterTrac tool isn't included in your current plan…", with `plan_required` and an informational plans link |
| Rate limited | 429, `Retry-After: 60` | "Rate limited. Try again in a minute." |
| League not found or ambiguous | Tool error | Says no league matched, or lists the member's matching teams in `choices` |
| Private ESPN league | Result with `needsAuth` | The league is private on ESPN, so live data isn't available |
| Host temporarily unavailable | Result with `notes` | Falls back to the last synced roster and says so |
| Service unavailable | 503 | "Database is temporarily unavailable." |

## Rate limits

60 tool calls per minute per member.

## Support

contact@rostertrac.com · https://www.rostertrac.com/support
