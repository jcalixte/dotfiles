---
name: artefact
description: Publish a typed Artefact to artefacts.apoena.dev — a Plan (the implementation plan a trusted, capable agent executes) or a Research (what was investigated, found and recommended). Invoked as `/artefact plan`, `/artefact research`, or `/artefact plan research` for both. Publish a Plan only when the user explicitly asks for one; it is not how an agent makes a plan for its own work (a markdown file, another skill such as superpowers:writing-plans, or a list in the reply does that). Not needed for an answer that fits in the reply.
---

<what-to-do>

The argument picks the Kind: `plan`, `research`, or both (publish the Research first so the Plan can cite it). No argument → ask which.

An Artefact is **not** a summary of the conversation, nor a copy of walk-with-me or qfd output. It carries what is new: sequence, effort, risk and verification for a Plan; evidence and a recommendation for a Research. Anything already written down (CONTEXT.md, DESIGN.md, ADRs, a Remanso note) is cited as a **Basis**, never restated.

## When to publish

- **Plan: only on the user's explicit ask** (`/artefact plan`, or they ask for a Plan Artefact). When you, or another skill, need a plan, don't reach for this skill: write it in markdown, use the skill that fits (superpowers:writing-plans, …), or put it in the reply. Keep it as light as the work allows.
- **Research**: when it will be reused: Findings someone will rely on later, Options that were compared, or numbers that were measured. Not for an answer that fits in the reply.

If the user asks for an Artefact that looks unnecessary (the change is small enough to do now, it would restate a DESIGN.md, ADR or Remanso note, or the Steps are not known yet and `/walk-with-me` or `/qfd` should come first), say so in one line and publish it anyway: the call is theirs.

## 1. Check access

`$ARTEFACTS_TOKEN` must be set (`$ARTEFACTS_URL` defaults to `https://artefacts.apoena.dev`). In the Paseo container both come from the container environment (the host's compose `.env`), so every agent has them. If the token is missing, stop and tell the user. Do not search the filesystem for it.

## 2. Gather, don't re-ask

- **repo**: the repository's web URL, from `git remote get-url origin` rewritten to https (drop the user, the ssh port and `.git`: `ssh://git@git.apoena.dev:22222/julien/artefacts.git` → `https://git.apoena.dev/julien/artefacts`). It must be exactly `https://host/owner/name`; that is the **Project** the Artefact is filed under. Always set it on a Plan (the API rejects a Plan without it). Set it on a Research only when its Question is about that repository; leave it out for Research that is not about a codebase.
- **slug**: kebab-case, a readable name for the work. It appears in the URL but does not identify the Artefact.
- **key**: the 7-character **Key** the API gave the Artefact on its first publish. Leave it out for new work. To publish a new **Revision**, send the Key of the Artefact you are revising: it is the tail of its URL (`…/pagination-3lbq2k7` → `3lbq2k7`) and is printed in its Agent projection. With a Key you may change the `slug` or the `repo`, and old links keep working. Do not list the existing Artefacts first: the publish call tells you if the slug is taken.
- **Basis**: look for `CONTEXT.md`, `DESIGN.md`, `docs/adr/*`. Cite them as `{"id":"B1","ref":"docs/adr/0002-x.md@<short sha>"}` using `git log -1 --format=%h -- <file>`. Cite Remanso notes as `{"id":"B2","url":"https://remanso.space/..."}`.
- Read the code the Plan touches so Areas are real paths and Steps are executable.

## 3. Write the JSON

The contract is in [SCHEMA.md](SCHEMA.md). Full worked examples, valid against the live API:

- Plan: https://git.apoena.dev/api/v1/repos/julien/artefacts/raw/examples/plan.json
- Research: https://git.apoena.dev/api/v1/repos/julien/artefacts/raw/examples/research.json

Write it to `/tmp/artefact-<slug>.json`.

### Quality bar for a Plan

The API rejects structural gaps (every Step verified by a Check, every Decision implemented by a Step, no dependency cycles). These checks are on you:

- **Goal** states the outcome and why it matters, in one or two sentences each.
- **Decisions** are only choices made for *this* work, each with the real alternatives it rejected and why. A choice an ADR already made is a Basis on the Step, not a Decision.
- **Steps** are sized S/M/L and executable by a capable agent without asking you anything. Add `do` only where the title isn't enough. Keep each Step one reviewable change. Steps that touch the same Area are chained with `after`, because two agents editing one file at once clash; the API would otherwise put them in one `parallel` layer.
- **Checks** are commands wherever possible (`run`), with an observable `expect`.
- **Every Step proposes an Assignment**: the `subagent`, `model` and `skills` that fit it, so the implementing agent can dispatch it without re-deciding. The implementer may override it but must report the override and its reason. Leave a field out rather than guess, and leave `subagent` out where briefing a subagent would cost more than the Step.
  - `subagent`: an agent type the Agent tool offers in your session, named exactly (`general-purpose`, `Explore`, `caveman:cavecrew-builder` for a bounded 1–2 file edit). Leave it out for a Step the implementing agent should do itself: small, or needing the context of the Step before it.
  - `model`: `haiku` for mechanical work (renames, the quality pass, a narrow edit with a clear spec), `sonnet` for ordinary implementation, `opus` for Steps that need design judgement or hard reasoning (a new model, a tricky migration, a concurrency fix). Size is not the criterion: an L rename is still `haiku`.
  - `skills`: names from your skill listing, without the slash. `superpowers:test-driven-development` on Steps that add behaviour with tests; `superpowers:systematic-debugging` on a Step that fixes a bug whose cause is not known yet; the project's domain skills (`apoena-gleam-backend`, `web-dev`, …) where they apply.
- **UI Steps name their design skills.** A Step that creates or reshapes a page, screen or component has `product-design` in `skills` (one aesthetic direction, hierarchy, WCAG 2.2 AA, self-review at 360/768/1440px). A Step that adds or changes transitions, enter/exit, hover/press feedback, loading states or scroll behaviour has `motion-design`. When several UI Steps each add motion, put the motion in one `motion-design` Step `after` them that `touches` their Areas, so it is tuned once and stays consistent. Backend-only Plans name neither.
- **Risks**: only real ones, rated 1–3 for likelihood and impact, each mitigated by a Step or Check where possible.
- **The last Step is a quality pass**, so comments and prose agents add while implementing get cleaned once, over the whole diff. It comes `after` every Step nothing else depends on, `touches` every Area, and has its own Check:

  ```json
  { "id": "S<n>", "title": "Quality pass: /prune-comments, then /ai-writing-tropes", "size": "S",
    "after": ["<every Step nothing else depends on>"], "touches": ["<every Area>"],
    "subagent": "general-purpose", "model": "haiku", "skills": ["prune-comments", "ai-writing-tropes"],
    "do": "Scope both to what this Plan changed (git diff from the commit before the first Step). /prune-comments: delete comments that restate code or narrate the work, promote what a name can carry. /ai-writing-tropes: rewrite the prose this Plan added (docs, README, kept comments, UI copy) to remove the tropes. No behaviour change." }
  { "id": "C<n>", "title": "Quality pass changes no behaviour", "run": "<the project's test, typecheck and lint commands>",
    "expect": "all pass; the pass's diff holds only removed comments, comments promoted into names, and reworded prose", "verifies": ["S<n>"] }
  ```
- No open questions. If something is undecided, settle it with the user before publishing.

### Quality bar for a Research

- **Findings** are claims, each backed by Sources, with honest confidence.
- **Data** holds only numbers you measured or quoted, each with its Source. These become the charts.
- Add **Options** and weighted **Criteria** whenever you compared alternatives; score every Option on every Criterion (1–5).
- **Gaps** say what you could not establish and which Findings that weakens.
- The **Recommendation** rests on Findings and may pick an Option.

## 4. Publish

```bash
curl -sS -X POST "${ARTEFACTS_URL:-https://artefacts.apoena.dev}/api/artefacts" \
  -H "Authorization: Bearer $ARTEFACTS_TOKEN" -H "content-type: application/json" \
  --data-binary @/tmp/artefact-<slug>.json
```

- `201` returns `{key, revision, url, warnings}`. Fix any warning that points at a real gap and republish with that `key`.
- `400`/`422` returns `{"problems": [...]}` with exact paths. Fix every one and re-POST.
- `409` with `existing: {key, kind, title}` means you sent no `key` and the slug is already taken in that Project. If `existing` is the Artefact you meant to revise, re-POST with its `key`; otherwise pick another slug. Never add a Revision to work that is not yours to revise.
- `409` without `existing` means the `key` belongs to an Artefact of the other Kind.
- `404` means no Artefact has that `key`.

## 5. Hand off

Print, and stop there. Starting the implementing agent is the user's call.

```
Reader:  https://artefacts.apoena.dev<url>
Repo:    <repo>
Handoff: In the repository <repo>:
         Implement the Plan `<slug>` (Key <key>) revision <n>. Read it with
         curl -sS -H "Authorization: Bearer $ARTEFACTS_TOKEN" "$ARTEFACTS_URL/api/artefacts/<key>?view=agent"
         and report Progress as its last section says. Run each Step as its
         assign: line says (subagent, model, skills). If you run one differently,
         report it with `ranAs` in its Progress, even on done. Steps sharing an
         Area stay in one agent, in sequence. Your final report lists every
         deviation.
```

`<url>` is the `url` the publish returned. For a Research, the handoff line says "Read the Research …" instead, and the `Repo:` line and "In the repository" prefix appear only if it has a `repo`.

</what-to-do>

<supporting-info>

## Language

Use these terms verbatim (glossary: https://git.apoena.dev/api/v1/repos/julien/artefacts/raw/CONTEXT.md): Artefact, Kind, Plan, Research, Project, Key, Slug, Revision, Basis, Goal, Decision, Step, Size, Check, Risk, Area, Question, Finding, Source, Datum, Option, Criterion, Gap, Recommendation, Agent projection, Progress.

## Implementing a Plan (for the agent that receives the handoff)

Read the Agent projection, not the JSON: it lists Steps by layer with links inline. A Step's `assign:` line is its proposed Assignment: dispatch it with the Agent tool using that `subagent_type` and `model`, and start the subagent's prompt by telling it to invoke those skills before working. With skills but no subagent, do the Step yourself and invoke the skills. You may override an Assignment for a reason (the agent type or skill is not available here, or the Step turned out smaller or harder), but an override you don't report is a silent deviation: add `"ranAs": {"subagent"?, "model"?, "skills"?, "reason"}` to that Step's Progress report (leave `subagent` out when you did it yourself), also on `done`, and list every deviation in your final report without waiting to be asked. Steps in a layer marked `parallel` may go to parallel subagents (superpowers:dispatching-parallel-agents). Steps sharing an Area stay in one agent, in sequence, even in a `parallel` layer: concurrent edits to one file clash, and pre-writing the shared part to dodge that is still a deviation to report. A subagent reports its own Step's Progress. Report each Step as `doing` when you start and `done` or `blocked` when you finish, and each Check as `pass` or `fail`, using the `curl` line in its PROGRESS section. Julien watches Progress live on the Story.

</supporting-info>
