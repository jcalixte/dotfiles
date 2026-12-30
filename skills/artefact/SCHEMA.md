# Artefact JSON contract

`?` marks an optional field. Ids are unique within the Artefact, start with a letter and use letters, digits, `-` or `_`. Every `…Id[]` must point at a node of the named type. Convention: B Basis, D Decision, A Area, S Step, C Check, R Risk; W Source, F Finding, N Datum, O Option, K Criterion, G Gap.

```ts
type Artefact = {
  kind: "plan" | "research"
  key?: string               // the Artefact's Key: omit for new work, send it to publish a new Revision
  slug: string               // kebab-case, unique within the Project; readable part of the URL, may change when `key` is sent
  title: string
  repo?: string              // repository web URL, exactly https://host/owner/name: required on a Plan, on a Research only when it is about that repository
  basis?: { id: string; ref?: string; url?: string; note?: string }[]  // exactly one of ref ("path@sha") or url
} & (Plan | Research)

type Plan = {
  goal: { text: string; why: string; basis?: BasisId[] }
  decisions?: { id; title; chose: string; why: string;
                rejected?: { option: string; because: string }[];
                basis?: BasisId[]; cites?: string[] }[]   // cites: "<research key>#<node id>"
  areas?: { id; path: string; note?: string }[]
  steps: { id; title; size: "S" | "M" | "L"; do?: string;
           subagent?: string;   // proposed subagent type, as the Agent tool names it: "general-purpose", "caveman:cavecrew-builder"
           model?: string;      // proposed model: "haiku" | "sonnet" | "opus" | …
           skills?: string[];   // proposed skills, named without the slash: ["superpowers:test-driven-development"]
           after?: StepId[]; implements?: DecisionId[]; touches?: AreaId[]; basis?: BasisId[] }[]
  checks: { id; title; run?: string; expect: string; verifies: StepId[] }[]
  risks?: { id; title; likelihood: 1 | 2 | 3; impact: 1 | 2 | 3; mitigatedBy?: (StepId | CheckId)[] }[]
}

type Research = {
  question: { text: string; why: string; basis?: BasisId[] }
  sources: { id; title; at: string /* URL, path or command */; read: string /* YYYY-MM-DD */ }[]
  findings: { id; claim: string; confidence: "high" | "medium" | "low"; sources: SourceId[]; basis?: BasisId[] }[]
  data?: { id; label: string; value: number; unit: string; option?: OptionId; source: SourceId }[]
  options?: { id; name: string; summary?: string; scores?: Record<CriterionId, 1 | 2 | 3 | 4 | 5> }[]
  criteria?: { id; name: string; weight: 1 | 2 | 3 | 4 | 5 }[]
  gaps?: { id; text: string; weakens?: FindingId[] }[]
  recommendation: { text: string; option?: OptionId; supportedBy: FindingId[] }
}
```

## Rejected (422)

- A Step no Check verifies; a Decision no Step implements; a Check that verifies nothing; a cycle in `after`; a Plan with no Steps.
- A Finding with no Source; a Recommendation with no `supportedBy`; a Research with no Findings.
- Unknown ids, links to the wrong node type, duplicate ids, out-of-range ratings.
- A Plan without `repo`; a `repo` that is not `http(s)://host/owner/name`; a Basis `url` that is not http(s); a Basis `ref` that is not `path@commit`.
- A field the contract does not list (a misspelt `after` is an error, not an ignored field). `project` is no longer a field: the Project is derived from `repo`.
- Empty `text`, `why`, Step `title`, `subagent`, `model` or skill, Check `expect` or Finding `claim`.
- A skill named with its leading `/` (`"/product-design"`): write `"product-design"`.

## Warnings (published, shown on the Story)

Unmitigated Risk, Step touching no Area, Area no Step touches, Gap weakening nothing, Source nothing cites, Option not scored on every Criterion, Basis no node cites.

## Charts the Story derives

Data with the same `label` become one bar chart, one bar per Option. Datum `value`s are compared only within a `label`, so keep units consistent within one.
