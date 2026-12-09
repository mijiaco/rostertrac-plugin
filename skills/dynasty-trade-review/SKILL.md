---
name: dynasty-trade-review
description: >-
  Review a proposed fantasy football trade through RosterTrac: dynasty value for both
  sides in that league's scoring, fantasy salary and cap impact for contract leagues,
  roster fit, and player news, ending in a clear verdict. Use when the user asks
  "should I do this trade", "is this fair", "who wins this trade", to evaluate an offer,
  or to compare trade packages in a RosterTrac, MyFantasyLeague (MFL), Sleeper, ESPN, or
  Fantrax dynasty, keeper, salary-cap, or IDP league. Handles players and draft picks.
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
  - Picks use labels like `"2027 Round 1 Pick 5"` with `kind: "pick"`. If the user gave
    no slot, use `"2027 Round 1"`.
  - For every pick in the trade, ask the user for the pick number (e.g. "1.05" or
    "pick 5 of the 1st"). If they don't know it, ask where the original owner is likely to
    finish; the worst team picks first. If they still can't say, assume the middle of the
    round and say that you did. The pick number feeds the adjustment in step 2.

## 2. Value it

- Call `trade_value` with `league_id`, `give`, and `receive`.
  - Leave `salary` and `contractYears` out unless the user gave them. The tool fills in
    fantasy contracts from the league host.
  - It returns a value for each asset, `giveTotal`, `receiveTotal`, `favors` (`you` or
    `trade_partner`), `fairness`, and a `summary`. Use `favors` for direction. `delta`
    is give minus receive, so a negative delta is good for the user.
  - If any asset has `matched: false`, or `unknownCount` is above 0, something wasn't
    valued. Name the asset and ask the user to clarify before giving a verdict.
- **Adjust pick values for slot.** RosterTrac currently values future-year picks by round
  only, so 1.01 and 1.12 come back the same. Until the site handles slots, slide each pick
  between its round's value and the next round's value:
  1. For each round that appears in the trade, call `trade_value` once with `give` as
     `"YYYY Round r"` and `receive` as `"YYYY Round r+1"` (both `kind: "pick"`, same
     year). Read **R** (round r's value) and **N** (round r+1's value) from the result.
  2. With **T** teams (`scoring.numTeams` from `my_leagues_and_teams`) and slot **s**,
     the adjusted value is `R - (s - 1) / (T - 1) * (R - N)`. Pick 1 is worth the full
     round value, and the last pick in the round is worth about the next round's value.
     Example, 12 teams, R = 6000, N = 4000: pick 1.01 = 6000, 1.06 ≈ 5091,
     1.12 = 4000.
  3. Skip the adjustment when the tool already priced the slot, i.e. the slotted
     label's value differs from the plain `"YYYY Round r"` value (this happens in the
     current draft year). Also skip it when the round r+1 pick comes back unmatched;
     keep the tool's value in either case.
  4. Rebuild each side's total: the tool's total, minus the tool's pick values, plus the
     adjusted pick values. Decide who the trade favors from these adjusted totals.
  5. When you show the numbers, label them "pick values adjusted for slot" and show both
     the tool's figure and the adjusted figure for each pick, so the user can see what
     changed.
- In a contract league, also call `my_league_contracts`. It returns `salarySpent` and,
  when the host shares them, `salaryCap` and `capRoom`. Cap after the trade is
  current room + outgoing salaries - incoming salaries. If the cap is `null`, report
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
