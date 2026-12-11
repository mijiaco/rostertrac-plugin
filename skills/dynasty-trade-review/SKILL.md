---
name: dynasty-trade-review
description: "Review a proposed fantasy football trade through RosterTrac: dynasty value for both sides in that league's scoring, fantasy salary and cap impact for contract leagues, roster fit, and player news, ending in a clear verdict. Use when the user asks 'should I do this trade', 'is this fair', 'who wins this trade', to evaluate an offer, or to compare trade packages in a RosterTrac, MyFantasyLeague (MFL), Sleeper, ESPN, or Fantrax dynasty, keeper, salary-cap, or IDP league. Handles players and draft picks."
---

# Dynasty trade review

RosterTrac's MCP server (`rostertrac`) values trades with the same engine as the
RosterTrac trade calculator, using the scoring and settings of the user's league. Every
tool is read-only: you review the trade, and the user accepts or declines it on their
host site.

## 1. Pin down the trade

- Which league:
  - Call `my_leagues_and_teams`.
  - If the user named a team or league, use it. `league_id` also accepts a team name,
    a league name, or `"primary"`.
  - If more than one league could fit, ask which one, listing the team names.
  - Note the league's `scoring.mode`. `Contract Dynasty` means salaries and contract
    years matter.
- What each side gets:
  - **give** is what the user sends; **receive** is what they get. Confirm the direction
    if it's unclear.
  - Picks use labels like `"2027 Round 1 Pick 5"` (or `"2027 1.05"`) with
    `kind: "pick"`. RosterTrac prices the slot: 1.01 is worth more than 1.06, which is
    worth more than 1.12.
  - For every pick in the trade, ask the user for the pick number (e.g. "1.05" or
    "pick 5 of the 1st"). If they don't know it, ask where the original owner is likely to
    finish; the worst team picks first. If they still can't say, use `"2027 Round 1"`
    (valued as a mid-round pick) and say that you did.

## 2. Value it

- Call `trade_value` with `league_id`, `give`, and `receive`.
  - Leave `salary` and `contractYears` out unless the user gave them. The tool fills in
    fantasy contracts from the league host.
  - It returns a value for each asset, `giveTotal`, `receiveTotal`, `favors` (`you` or
    `trade_partner`), `fairness`, and a `summary`. Use `favors` for direction. `delta`
    is give minus receive, so a negative delta is good for the user.
  - If any asset has `matched: false`, or `unknownCount` is above 0, something wasn't
    valued. Name the asset and ask the user to clarify before giving a verdict.
- In a contract league, also call `my_league_contracts`. It returns `salarySpent` and,
  when the host shares them, `salaryCap` and `capRoom`. For MyFantasyLeague these follow
  the league's own cap rules (per-team caps, partial IR/taxi salaries, dead money), which
  the `notes` spell out. Cap after the trade is current room + outgoing salaries -
  incoming salaries; if a player goes to or comes off IR or the taxi squad, use the
  percentage in `notes`. If the cap is `null`, report
  only how much the user's total salary goes up or down, and ask what the league's cap is
  if it matters.
- Optional checks, when they matter:
  - Call `league_player` for each incoming player to confirm the other franchise actually
    rosters him and to see his contract and roster status.
  - Call `player_news` for any player with an injury, suspension, or role change that
    could swing the deal.
  - Call `rankings` (side `offense` or `idp`, with a position) to show where the key
    players rank.

## 3. Verdict

Lead with one line: **Accept**, **Decline**, or **Counter**, with the main reason.

Then a short breakdown:
- **Value:** what each side's total is and the gap, as `trade_value` returns it. Describe
  the gap in plain terms, such as "about a late first-round pick of value."
- **Cap:** for contract leagues only. Room before and after, plus any long or expensive
  contract being taken on or shed.
- **Fit:** how the trade changes the user's starting lineup at each position, including
  IDP slots, and whether it suits a contender or a rebuild. Ask which they are if it
  matters and isn't clear.
- **Risk:** age, injury, or news concerns, sourced from the tools.

For a **Counter**, name one specific tweak, such as adding a pick or swapping one player,
and run `trade_value` again to show the revised numbers.

Rules:
- Base value claims on `trade_value`, not memory. If a player or pick can't be matched,
  say which one and ask the user to clarify. Don't guess.
- Never state NFL contracts as fantasy contracts. RosterTrac salaries are the league's
  fantasy salaries.
- This is the user's decision. Give a clear lean, not a guarantee.
