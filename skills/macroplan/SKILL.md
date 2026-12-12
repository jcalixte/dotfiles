---
name: macroplan
description: Generate valid Macroplan TOML — the source file the macroplan app parses into a week-by-week delivery plan (features with an Original Estimate baseline, re-estimate slips, deliveries, learnings, statuses, areas, steps, breaks and milestones). Use when the user wants to author, draft, or scaffold a macroplan plan file, or invokes /macroplan with a description of what to plan.
---

# Generate Macroplan TOML

Turn a plan description into valid Macroplan TOML the app can parse. **Output only a single ```macroplan code block** (macroplan-fenced, TOML syntax inside) ready to paste into the app's editor or save as a `.toml` file — no surrounding prose unless the user asks for an explanation.

If the user hasn't given you a feature's `start` or `original` date (or a Step's `weeks`), ask for it (or restate a sensible assumption and proceed). Never invent a `delivered` date — a feature is delivered only if the user says so.

## Schema (authoritative)

A machine-readable JSON Schema ships next to this skill as `macroplan.schema.json` (kept in sync with `public/macroplan.schema.json` in the macroplan repo; the prose contract is `docs/format.md`) — read it when you need the exact validation rules beyond the summary below.

Top-level keys:

- `macroplan_version` — optional integer, current is `5`. Always emit `5`: nested items are Steps, written as `[[step]]` blocks, and a Feature with Steps carries the `start` that anchors them. (A v4 file put that `start` on the first leaf Step instead; an unmarked file is read as v5, so never write the v4 shape.)
- `title` — string. Always include one; defaults to `"Untitled Macroplan"` if omitted.
- `start` / `end` — optional dates. They **only widen** the week span with lead-in / trailing weeks; they never clip a feature. Omit both to auto-fit. Use `end` to reach a Break after the last marker (Breaks never widen the span).

`[[feature]]` blocks (one per Feature, in author order). A Feature is dated, never sized in weeks, and never nests:

| Key | Type | Meaning |
| --- | --- | --- |
| `name` | non-empty string, **required** | Unique plan-wide. Milestones and a Step's `feature` reference this exact string. |
| `start` | date | First week. **Required on every Feature**: with Steps, it is the week its first leaf Step starts. |
| `original` | date | Original Estimate — the immovable baseline. Required on a Feature without Steps. |
| `reestimates` | array of dates | Feature without Steps only. Later weeks the estimate slipped to, each later than `original`. |
| `delivered` | date | The week it actually shipped (Feature without Steps only). Omit while in flight. |
| `learning` | string | Takeaway captured after delivery. |
| `status` | `"on-track"` \| `"at-risk"` \| `"off-track"` | In-flight confidence. |
| `problem` | non-empty string | Why it's in trouble, stated as fact. at-risk / off-track only. |
| `countermeasure` | non-empty string | The action that answers the problem. **Required** when at-risk, **forbidden** otherwise. |
| `area` | non-empty string | Groups Features into a labelled band. Matched case-insensitively. Its Steps sit in it. |

A `[[feature]]` takes no `parent`, `weeks` or `reestimate_weeks`: the parser rejects them.

`[[step]]` blocks (a piece of a Feature, sized by a Duration; in author order):

| Key | Type | Meaning |
| --- | --- | --- |
| `feature` | non-empty string, **required** | The `name` of the Feature this Step belongs to. |
| `name` | non-empty string, **required** | Unique within its Feature (two Features may each have a Step named "Design"). |
| `parent` | non-empty string | Name of another Step of the **same Feature** that this Step is part of. Absent: the Step belongs to the Feature directly. |
| `weeks` | integer ≥ 1 | Planned Duration. **Required** on a Step without Steps. |
| `reestimate_weeks` | array of integers ≥ 1 | Re-estimated Durations, each longer than the one before (and than `weeks`). |
| `start` | date | On a **later** leaf Step only: the week it starts, **unlinked** from its predecessor. Never on the first leaf Step (it starts at its Feature's `start`), never before the Feature's `start`. |
| `with` | non-empty string | Name of an earlier Step of the **same Feature** this leaf Step **starts alongside** (parallel work). Not with `start`, not on the first leaf Step, not on a Step with Steps. |
| `delivered` | date | The week it actually shipped (Step without Steps only). Omit while in flight. |
| `learning`, `status`, `problem`, `countermeasure` | as on a Feature | Same rules as on a Feature. |

`[[milestone]]` blocks: `name` (required), `week` (date, required), `requires` (array of **Feature** names — never a Step; requiring a Feature with Steps means all its Steps delivered).

`[[break]]` blocks — weeks the whole team is off, drawn only (move no date): `name` (required), `from` (date, required), `to` (date, optional, inclusive; defaults to `from`).

### Steps

Write nesting as `[[step]]` blocks that name their Feature with `feature`; never use TOML nested tables. **The Feature's `start` anchors its Steps**: the first leaf Step in file order starts that week. **Steps chain in file order**: each starts the week after the one before ends.

| Position | Carries | Must not carry |
| --- | --- | --- |
| Feature without Steps | `start`, `original`, `reestimates`, `delivered` | `weeks`, `reestimate_weeks`, `parent` |
| Feature with Steps | `start` (required — the anchor), `original` (optional — the promise), `status`, `problem`, `countermeasure`, `learning`, `area` | `reestimates`, `delivered` — both derived |
| Step without Steps | `weeks` (required), `reestimate_weeks`, `delivered`; `start` to unlink, or `with` | `original`, `reestimates`, `area` |
| Step with Steps | `status`, `problem`, `countermeasure`, `learning` | `start`, `with`, `delivered`, `weeks`, `reestimate_weeks` — all derived |
| First leaf Step of a Feature | as a Step without Steps; it starts at its Feature's `start` | `start`, `with` |

- A **later leaf Step with its own `start`** starts that week whatever its predecessor does (overlap or gap allowed); its predecessor's slips no longer reach it, and the chain carries on from it. To unlink a Step that has Steps, set `start` on its first leaf Step.
- **Parallel Steps: use `with`, not `start`.** A leaf Step with `with = "<earlier Step>"` starts the week that Step starts and moves with the chain (a slip before it moves both); the Step after them waits for whichever ends later. Prefer it over a `start` date whenever two Steps run side by side (e.g. iOS and Android after a shared Spec).
- A Step with Steps derives its dates from them: start = earliest Step's, Original Estimate = latest Step's, delivered once every Step is. A Feature with Steps keeps its own `start` and derives the rest the same way.
- **Keep a Feature's `original` when you break it into Steps** if it was already committed: it stays the promise on-time/late is judged against, and Steps forecast past it show the Feature slipping. Omit it only when the Steps' plan is the commitment.
- `parent` names a Step of the same Feature (not a Feature, not a Step of another Feature).

### Dates

- Write dates as **unquoted TOML date literals**: `2026-06-15`. Arrays too: `reestimates = [2026-06-29, 2026-07-13]`.
- Any day snaps to that week's **Monday** — prefer Mondays for readability.

## Authoring rules (don't get these wrong)

- **Never move `original`.** To show a slip, append to `reestimates` (or `reestimate_weeks` on a Step); the baseline stays put.
- **Never author on-time vs. late, overdue, or forecasts.** The app derives them from the dates and today's week. There is no "now" field and no "late" status.
- **`status` is in-flight only.** Once delivered, drop `status`/`problem`/`countermeasure` and add a `learning`.
- **Texts match the Status.** on-track or none → no `problem`, no `countermeasure`. at-risk → `countermeasure` (+ optional `problem`). off-track → no `countermeasure` (+ optional `problem`). There is no `note` key.
- Keep `problem`, `countermeasure`, `learning` to one line, ≤ 80 characters.
- **`requires`, `feature` and `parent` must match names exactly**: `requires` and `feature` name Features, `parent` names a Step of the same Feature. A mismatch fails the parse.
- An **overdue** feature isn't a field — express the trouble with `status` at-risk (plus `countermeasure`) or off-track, and a `problem`.

## Minimal template

```macroplan
macroplan_version = 5
title = "My plan"

[[feature]]
name = "First feature"
start = 2026-06-01
original = 2026-06-15
status = "on-track"
```

## Worked example (covers every state)

```macroplan
macroplan_version = 5
title = "Q3 — Checkout revamp"

# Optional span: only widens the auto-fit range.
start = 2026-05-25
end = 2026-08-03

[[feature]]
name = "Auth"
area = "Platform"
start = 2026-06-01
original = 2026-06-15
delivered = 2026-06-15          # on/before original → on-time
learning = "Spiking the OAuth flow first paid off — do spikes earlier."

[[feature]]
name = "Payments"
area = "Platform"
start = 2026-06-01
original = 2026-06-15
reestimates = [2026-06-29, 2026-07-13]   # two slips
delivered = 2026-07-20          # after original → late
learning = "Vendor lead time was the constraint — derisk vendors up front."

[[feature]]
name = "Dashboard"
area = "Product"
start = 2026-06-01
original = 2026-06-08           # past 'now', undelivered → overdue
status = "off-track"            # no countermeasure, by definition
problem = "No owner since the reorg."

[[feature]]
name = "Search"
area = "Product"
start = 2026-06-08
original = 2026-06-22
reestimates = [2026-07-06]      # slipped once, still in flight
status = "at-risk"              # at-risk always names its countermeasure
problem = "Third-party search API is flaky."
countermeasure = "Spike a fallback on the in-house index."

[[feature]]
name = "Notifications"          # no area → unlabelled band, rendered first
start = 2026-06-22
original = 2026-07-06
status = "on-track"

# A Feature with Steps keeps its start (the anchor); its Steps chain in file order.
[[feature]]
name = "Checkout flow"
area = "Product"
start = 2026-06-01              # the first leaf Step starts here
status = "at-risk"
problem = "Vendor slip is eating the buffer."
countermeasure = "Cut Rollout to the two largest markets."

[[step]]
feature = "Checkout flow"
name = "Vendor contract"
weeks = 2
delivered = 2026-06-15

[[step]]
feature = "Checkout flow"
name = "Integration"
weeks = 3
reestimate_weeks = [4]          # Duration slipped from 3 to 4 weeks

[[step]]
feature = "Checkout flow"
name = "Docs"
with = "Integration"            # parallel: starts when Integration does, moves with it
weeks = 2

[[step]]
feature = "Checkout flow"
name = "Rollout"                # broken down into Steps: carries no weeks

[[step]]
feature = "Checkout flow"
name = "Pilot"
parent = "Rollout"
start = 2026-07-20              # unlinked: waits for a fixed date, not the chain
weeks = 2

[[break]]
name = "Summer offsite"
from = 2026-07-27
to = 2026-07-31

[[milestone]]
name = "MVP go-live"
week = 2026-07-06
requires = ["Auth", "Payments", "Dashboard"]

[[milestone]]
name = "Beta launch"
week = 2026-07-13
requires = ["Search", "Checkout flow"]
```

## Before returning, check

1. Every Feature without Steps has `name`, `start`, `original`; every Feature with Steps has `start` and no `reestimates`/`delivered`; every Step without Steps has `weeks`; the first leaf Step of each Feature has no `start` and no `with`; no Step with Steps carries dates or `weeks`; `macroplan_version = 5`.
2. Dates are unquoted literals; `reestimates` are later than `original`; `reestimate_weeks` strictly grow past `weeks`.
3. No Feature or Step has both `delivered` and `status`; no `note`; every at-risk Feature or Step has a `countermeasure` and no other has one; `problem` only on at-risk/off-track.
4. Feature names are unique plan-wide, Step names unique within their Feature; every Step's `feature` and every `requires` entry matches a Feature `name` exactly; every `parent` matches a Step of the same Feature; `area` only on Features; no `[[feature]]` has `parent`, `weeks` or `reestimate_weeks`.
5. Output is a single ```` ```macroplan ````-fenced block of valid TOML and nothing the parser would reject.
