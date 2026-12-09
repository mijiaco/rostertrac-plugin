---
name: weekly-lineup-check
description: >-
  Check this week's fantasy football lineups through RosterTrac: find injured, out, or
  on-bye starters and empty slots, compare them with bench options using league-scored
  projections, snap share, and news, and recommend start/sit swaps. Use when the user
  asks to check, review, or set their lineup, asks who to start or sit this week, asks
  "am I good for this week", or names a RosterTrac, MyFantasyLeague (MFL), Sleeper,
  ESPN, or Fantrax team. Covers offense and IDP.
---

# Weekly lineup check

RosterTrac's MCP server (`rostertrac`) reads the signed-in member's own leagues live from
the host site. Every tool is read-only: you can recommend changes, but the user makes them
on MFL, Sleeper, ESPN, or Fantrax.

## 1. Pick the leagues

- Call `my_leagues_and_teams` once. Each entry has `id`, `platform`, `teamName`,
  `leagueName`, a `primary` flag, and a scoring summary (starters by slot, PPR, IDP).
- Which leagues to check:
  - The user named a team or league: use that. `league_id` also accepts a team name,
    a league name, or `"primary"`.
  - The user said "all my teams" or similar: check every entry with a real platform
    (`mfl`, `sleeper`, `espn`, `fantrax`).
  - Otherwise: check the `primary` team and offer to run the rest.
- Skip `platform: "manual"` entries. Those are watch lists, not lineups.

## 2. Read each lineup

- Call `my_lineup` with the league `id`.
- It returns starters, bench, IR, and taxi, with injury and bye flags and the current
  NFL week.
- It also returns a `flagged` list. Each entry has a `group` (`starter` or `bench`) and
  its `issues`. Start from the entries in the `starter` group.
- Also treat these as flagged:
  - A Doubtful starter.
  - An empty starter slot.
  - Team units (MFL positions like `TMQB`, `TMPK`, `TMPN`), which count as starters. A
    team unit on bye needs a replacement just like a player.
- A flagged bench player only matters if you would otherwise suggest starting him.
- Edge cases:
  - If `lineupSet` is false or `startersFromLastWeek` is true, the lineup isn't set
    yet and the starters shown are last week's; tell the user.
  - Pass along anything in `notes` that changes the answer, for example the week
    sources disagreeing.
  - If the result says `needsAuth` (private ESPN league), say RosterTrac can't read that
    lineup and move on.

## 3. Compare flagged starters with the bench

- For each flagged starter, pick the best one or two eligible bench players at that slot
  (same position, or FLEX- or IDP-eligible).
- Call `start_sit` with `league_id` and up to two names in `players`. It returns:
  league-scoring rank, the last 4 weeks, snap share, this week's projected points in that
  league's scoring, injury status, next opponent, and news.
- Projections:
  - Trust the league-scored projection over generic rankings.
  - If `start_sit` says the projection snapshot is from a past week, discount it and
    lean on snaps and recent production.
- For an injury that decides the call, `player_news` gives the latest report.
- Don't run `start_sit` for healthy starters with no flag unless the user asks for a
  full review. Keep the check fast.

## 4. Report

One short section per league, worst problems first:

- **Must fix:** players who are Out, on bye, or on IR in a starting slot, and any empty
  slot. Name the bench replacement and the reason in one line, for example
  "Projected 11.4 vs 6.2, 78% snaps."
- **Worth a look:** Questionable starters and close calls. Give your lean plus what news
  would change it (e.g. "if he's limited Friday, start X").
- **All set:** list leagues with nothing flagged in one line.

Rules:
- Name players exactly as the tools return them.
- Don't invent projections, injuries, or news. If a tool returns nothing for a player,
  say so.
- If a call fails, give its error message plainly and keep going with the other leagues.
- End by reminding the user to make the swaps on the host site, and to check again
  before kickoff if anything was Questionable.
