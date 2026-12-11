---
name: dantotsu
description: "Use when review remarks (quote + remark, from a reviewer, the author, an outside reader or the administration) need turning into defects in the quality register: grill in rounds on each defect (rule, rank, certitude, occurrence cause, non-detection cause), then on each countermeasure (PDCA, side effects, 2S); write the d-/cm-/cp- files; never rewrite the document."
---

Authorship rule (`docs/authorship.md`): the AI proposes, questions and checks. A human signs. No fact is invented to fill a template.

# Dantotsu: grilling defects and countermeasures

## When

Use this after a review (the review skill, a reviewer, an outside reader, feedback from the administration), or when the owner brings a loose batch of "quote + remark" pairs. The skill has two entry points: **defects** (steps 1–5) and **countermeasures** (steps 6–8). It **never rewrites** `sections/`, `meta.yaml`, `refs.yaml` or `docs/standards/` (Q8). The owner makes those corrections separately.

The owner is the human who signs the document and answers the grilling.

## Inputs

- Placeholders used below:
  - `<op>`: the operation's directory.
  - `<op-id>`: its identifier, `<year>/<NN-slug>`.
  - `<pdf>`: its compiled PDF.
- Remarks: any of pasted text with attribution ("<reviewer>, 2026-10-14: …"), `<op>/relecture/<date>.md`, PDF screenshots, a meeting-summary email or a meeting transcript. For a transcript, require the speaker-labelled version. Without it, an attribution is "inferred", and each defect must say so. On 16 October, three attributions out of fifteen were wrong.
- `<op>/sections/*.typ` and `<pdf>`. A remark targets a `fiche-*` piece from `data/quality/vocab.yaml`.
- `data/quality/vocab.yaml`, `docs/standards/*.md`, and `data/quality/runs.csv` if it exists. Written feedback from the administration gets certitude `retour-ministere`.

## Procedure: defects

1. Read `docs/standards/qualite.md` in full. The key points:
   - Q1: verbatim quote plus a locator.
   - Q2: rank by where the defect was found: A in a skill or `ttr check`, B at review, assembly or signature, C by an outside reader before filing, D after filing.
   - Q3: two causes.
   - Q4: certitude is stated, with a locator at the `loi`, `doctrine` and `jurisprudence` levels.
   - Q7: the log is append-only.
   - Q8: no rewriting.
2. **Intake.**
   - Split the remarks into candidates, one per quote. Give each a sequential label, `candidate N`, and use it in every round.
   - Locate each quote with `grep -n -F "<start of the quote>" <op>/sections/*.typ` and `pdftotext <pdf> - | grep -n -F "…"`. If a quote can't be located, ask the owner a named question and open no defect.
   - A remark that the same reviewer makes again on the corrected version is a **recurrence**. Add a log line to the existing `d-` and its `cm`, and open no new `d-`. The next `cm` goes up one level (Q6).
   - Record the starting commit: `git rev-parse --short HEAD`.
3. **Facts, gathered by subagents in the background.** Questions that don't depend on these facts go ahead without waiting. For each candidate:
   - **Rule:** `grep -n "<keyword>" docs/standards/*.md` gives candidate identifiers, or `sans-regle`.
   - **Legal force**, when the remark makes a claim about the law: query the project's legal RAG in offline lookup mode, if one is available (**never with `--clearance`**). It returns a locator, or "not verified in the RAG".
   - **Provenance:** `uv run ttr quality provenance <file:line> [--operation <op-id>]`. If it returns `model_note`, the line came from a subagent, and git-ai reports the parent session's model. Then a read-only `haiku` subagent also looks for the quote, or its closest ancestor, in `<session>.jsonl` and `<session>/subagents/` under the directory `model_note` names. The sessions are those in `data/quality/runs.csv` for this operation. It returns the session, the last `Skill` `tool_use` before the message, `message.model`, and the message that produced the text. If the directory belongs to another project, ask the owner for its name. If provenance can't be established, leave it empty and set `origin: inconnue`. Never guess.
   - **Stock** (Nomura, Asaichi step 2, cm-0028): search for the pattern at once in every operation's `sections/*.typ` and in the templates (`src/ttr/template/`, `lib/`). The scope depends on the rank:
     - A: the pieces from the same version of the skill.
     - B: everything produced since the skill's commit.
     - C: everything a reviewer has read.
     - D: the filed dossiers.

     Widen the search as soon as you find an occurrence. The defect records `stock`: searched, found, and where the occurrence starts and ends. Another document that has the pattern gets a defect in its own register, ranked by the stage that document is at.
4. **Grilling rounds.** The frontier is every decision whose prerequisites are settled.
   - Ask a whole round at once, as numbered questions. Give each a recommended answer, worded so that "yes" accepts it. Wait for the answers, then recompute the frontier.
   - Never give an identifier alone. Each question names the piece, quotes the passage, and recalls in one sentence what the targeted defect or `cm` said. Owner feedback, 2026-10-16: "change the grill so it doesn't just give me the id".

   Question format:

   ```
   ❓ **3. candidate 3 — rule.** "<quote>"; reviewer: "very AI". Candidates: S2 (AI turn of phrase), S5 (density).
   ➡️ S2, à revoir, certitude consensus.
   ```

   Ask the owner these decisions, in dependency order:
   1. Is this a defect, or is the remark disputed (→ `conteste`, with the reason)?
   2. `piece`, `rank`, `severity`.
   3. `rule`, or `sans-regle`.
   4. `certitude` (+ `locator_legal`).
   5. `process`, and `origin` from the provenance.
   6. `occurrence_class` + one sentence.
   7. `outflow_class` + one sentence.
   8. Is a countermeasure wanted now or not?

   Never ask the owner for facts. When reviewers disagree, record it as `opinion` with both names.
5. **End.** The frontier is empty when each candidate has its certitude and both causes, or is `inconnu` with its question written under *Compréhension commune* (shared understanding). Then:
   - Run `uv run ttr quality open defect --operation <op-id> --piece … --quote='…' --locator … --found-by … [--found-at YYYY-MM-DD]`.
     - Pass the quote in single quotes with `=`, because Typst quotes contain `$`, `` ` `` and `"`. Write an embedded apostrophe as `'\''`.
     - `--found-at` is the reviewer's date when the remark predates today.
     - "`sans règle`" in a review from the review skill becomes `rule: sans-regle`.
   - Fill in the frontmatter and the *Remarque* (remark) and *Compréhension commune* sections, with one log line per decision.
   - If a change point is named, run `uv run ttr quality open cp --class … --what='…'`.
   - Write the session note (see *Output*).
   - Run `uv run ttr quality index && uv run ttr quality check` until it reports 0 errors.

   `open defect` assigns the real `d-NNNNNN` IDs. The session note maps each candidate N to its d-. Finish by asking question 1 from *Questions*.

## Procedure: countermeasures

6. **Plan.** For each defect or group of defects (`targets` = `piece` × `rule` pairs), run `uv run ttr quality open cm --owner … --plan='…'` (same quoting), then grill the **Plan**:
   - The hypothesis, in one sentence.
   - `level`: instruction → marker → template → mechanism. If a targeted defect already has a `cm` in `echec`, the first question is "why didn't the previous one work?", and the new level must be strictly higher.
   - `side_effects`: the skills, rules and documents it touches, and what could break.
   - **2S:**
     - `uv run ttr standards show <id>` on the neighbouring rules and `uv run ttr standards usage` answer one question: "which existing rule or example already covers this, so we merge rather than add?" A standard keeps ≤ 10 rules.
     - `size`: line counts of the `SKILL.md` and of the standard's table, before → after. A skill stays ≤ 150 lines; past that, the measure removes as much as it adds.
   - `yokoten`: similar places.
7. **Do, Check.**
   - `commit` is filled in by whoever applies the change: the owner, or the skill launched in the session. That means the rule in its standard and its skill, `ttr standards sync`, `ttr quality index`, `docs/flux.md`, all in the same commit.
   - `check` is written **beforehand**: "zero recurrence over 3 documents" or "the reference set no longer reproduces it", plus "no new defect attributable to it" (Q5). It also covers the stock of the current document ("stock at 0", via `grep` or `ttr check`).
   - Refuse `close` or `sous-surveillance` without a `check`.
8. **Act.**
   - Status goes `proposee` → `appliquee` (commit) → `sous-surveillance`. It becomes `close` from the curve (`make board`); otherwise `echec` + `failed_why` (Q6).
   - Update `countermeasures` on the targeted defects and set their status to `contre-mesure`, with one log line on each side.
   - Tick `yokoten` place by place, with the date, at application time (Nomura, step 6). Fixing one instance by hand without fixing its template is a missed yokoten (d-000075).
   - Run `uv run ttr quality index && uv run ttr quality check` until it reports 0 errors.
9. **Application, when the owner says "let's apply".**
   - The skill still doesn't write the sections. Launch the relevant writing skill in the same session: the state-of-the-art skill for the problem statement and the state of the art, the document-writing skill for the context, the work and the results. The prose goes back through Codex on a brief.
   - Make one commit per group of `cm`, then set `appliquee` with the sha.
   - **Before writing "fixed":** recompile, render the touched pages to PNG (`typst compile --root . … --format png --ppi 70 <doc> "<tmp>/p-{p}.png"`), look at them, and reread each remark from the pass on the rendered page. A remark not rechecked on the PDF isn't closed: the same document took four passes on 16 October.
   - Then triage with the thirty-minute test (cm-0019): what doesn't survive a hurried reader goes.

## Questions

1. "<n> defects recorded (<a> A, <b> B, <c> C, <d> D), <k> `inconnu`, <j> disputed. Which countermeasure do we grill first?"
2. "Countermeasure cm-NNNN adds <x> lines and removes <y>. What do we merge?"

## Checks

- `git diff --name-only <starting commit> -- <op>/ data/quality/` and `git ls-files --others --exclude-standard <op>/ data/quality/` list only paths under `<op>/quality/`, `<op>/relecture/`, `data/quality/countermeasures/` and `data/quality/change-points/` (Q8).
- `uv run ttr quality index && uv run ttr quality check` prints no error lines.
- `grep -n 'clearance' <op>/relecture/<date>-dantotsu.md` returns nothing.
- Every `rule` cited exists: `grep -rn '\*\*<id> —' docs/standards/`.
- A defect is never deleted. It is disputed instead (`status: conteste`).
- Every `d-` has a log line dated today, and no earlier line is modified (`git diff` on the file shows only additions).
- Every `d-` opened in the session has `stock` (searched, found), even if empty.
- After an application, every remark from the pass has been reread on the recompiled PDF, and the session note says what isn't fixed and why.

## Output

`<op>/relecture/<date>-dantotsu.md` (for a second or third session on the same day, `-2`, `-3`):

```markdown
# Dantotsu session of <date>: <op-id>

- Operation: `<op-id>` · Commit: `<git rev-parse --short HEAD>` · Remarks from: <names>
- Defects: candidate 1 → d-000012 (fiche-verrou, S2, B, consensus), candidate 2 → d-000013 (fiche-etat-de-l-art, sans-regle, C, inconnu)…
- Countermeasures: cm-0003 (S2, instruction → template, check: zero recurrence over 3 documents)…
- Change points: cp-0001…

## Round 1
❓ … ➡️ … — Answer: …
```

## Next

- The owner then does one of two things:
  - has the document corrected (the document-writing skill, to go back through Codex and recompile) and commits the rule and the skill for each `cm` in `appliquee`;
  - or says "let's apply" (step 9).
- When the remarks come from a meeting with a reviewer outside the writing team, the session also produces the reply:
  - the decisions taken, the planned changes, and the open doubts, each with the field evidence that would change our minds. Never set the two opinions against each other.
  - It goes on a private Notion page shared with the participants, with an email text ready to paste.
- `make board` prints the quality board (`out/quality-board.pdf`). Roadmap: `docs/superpowers/handoff-dantotsu.md`.
