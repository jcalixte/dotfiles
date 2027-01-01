---
description: "Checklist of common AI writing tells to avoid when writing or editing prose: docs, READMEs, blog posts, PR descriptions, reports. Apply when producing or reviewing any human-facing prose."
---

# AI Writing Tropes to Avoid

Adapted from [tropes.fyi](https://tropes.fyi) by [ossama.is](https://ossama.is).

Write like a human: varied, imperfect, specific. One use of a pattern below may be fine; repeating it or combining several is the problem. Dashes and unnamed clause joins are the exception: fix every one.

Start with how sentences are built, because fixing the clause joins removes most punctuation tells.

## Sentence structure

### Unnamed clause joins

Two full clauses joined by ", and", a dash, a semicolon or a colon, hiding how they relate. For each join, ask what the second clause is to the first, then write that relation:

- Contrast: "but", "while".
- Consequence: "so". Reason: "because".
- Condition: "if", "when", or an imperative ("Put it first and the compiler warns you").
- Explanation of the first clause: a colon.
- New point: its own sentence.
- Skippable aside: parentheses, or cut it.

Keep ", and" for real pairs: list items, two parallel facts or two parallel instructions. Read each half on its own too, since a valid pair can hide another tell, most often a sufficiency claim (see "Finality tags").

- Bad: "A `String` is UTF-8, and indexing it by byte would cut a character in half." Good: "..., so indexing it by byte..."
- Bad: "Here is the whole thing, and it reads top-down." Good: "Here is the whole thing. Read it top-down."
- Bad: "The fix was simple — restart the worker." Good: "The fix was to restart the worker."

### Negative parallelism

"It's not X, it's Y" and its variants: "not because X, but because Y", "X -- not Y", "The question isn't X. The question is Y."

### Negation stacking

Two or more negations used for rhythm:

- Countdown to a reveal: "Not a bug. Not a feature. A design flaw.", "no database, no provider call, just the cookie signature".
- Doubled negation: "No setup, and no surprises.", "No hints here, and no looking back."
- Absence pile: "no `any`, no `as`, no `null` and no implicit conversion".

Say what the thing is or does instead. Keep a negation only when the reader expects the missing thing, then name what happens instead: "Gleam has no `null`, so a value can only be missing when its type is `Option`." Cut a negation that repeats the previous one or that the next sentence covers.

### Finality tags

A closing phrase insisting the claim is complete: "and nothing else", "nothing more, nothing less", "and that's it", "that's all", "full stop", "period". Delete it. If exclusivity is the point, use "only" and name what is excluded: "`<>` only joins Strings, so an Int has to go through `int.to_string` first."

Sufficiency claims are the same tell, and usually false: "is all X needs", "is all it takes", "all you need is", "the only part left", "the rest is details". They hide in summary lines (blurbs, takeaways) and in the second half of an ", and" pair, so check those one by one.

### Other sentence patterns

- Self-answered questions: "The result? Devastating."
- Anaphora: several sentences in a row with the same opening.
- Tricolons: reflexive groups of three (or four, or five), especially back to back.
- Filler transitions: "It's worth noting", "It bears mentioning", "Importantly", "Interestingly", "Notably".
- Trailing "-ing" analysis: "..., highlighting its importance", "..., reflecting broader trends".
- False ranges: "from X to Y" where nothing lies between ("from innovation to cultural transformation").

## Word choice

- Magic adverbs: "quietly", "deeply", "fundamentally", "remarkably", "arguably".
- "Delve", "certainly", "utilize", "robust", "streamline", and "leverage" or "harness" as verbs.
- Grandiose nouns: "tapestry", "landscape", "paradigm", "synergy", and figurative "ecosystem" or "framework".
- Dodging "is": "serves as", "stands as", "marks", "represents".

Literal technical uses are fine ("test harness", "Vue is a framework", "the npm ecosystem").

## Paragraphs

- Short punchy fragments for emphasis: "He published this. Openly. In a book."
- Lists disguised as prose: "The first wall is... The second wall is..."

## Tone

- False suspense: "Here's the kicker", "Here's the thing", "Here's what most people miss".
- Patronizing analogies: "Think of it as...", "It's like a..."
- "Imagine a world where..."
- Performed candour: "And yes, since we're being honest...", "This is not a rant; it's a diagnosis".
- Asserting obviousness instead of proving it: "The reality is simpler", "History is clear", "The real story is..."
- Inflated stakes: "will define the next era of computing".
- Teacher voice: "Let's break this down", "Let's unpack", "Let's dive in".
- Vague attributions: "experts argue", "industry reports suggest", or one source presented as several. Name the source or drop the claim.
- Invented labels posing as established terms: "the supervision paradox", "the acceleration trap", "workload creep".

## Formatting

### Dashes and middle dots

Em dash (—), en dash (–), double hyphen (--), spaced hyphen ( - ) and middle dot (·) all mark an unnamed clause join. Swapping the glyph for a comma or colon keeps the tell, so fix the join itself.

For lines of separated facts, mostly in UI text:

- Drop what the reader already gets elsewhere and say the rest in words: "0 feeds · this browser" becomes "Saved in this browser".
- Group facts by kind: "Feed · 2 days ago · 45 min" becomes the feed name on its own, with "2 days ago, 45 min" beside it. Separate with layout (a gap, a new line), not a glyph.

Conventional separators ("Episode | Feed | Site" in a page title), compound words and number ranges ("pages 10-20") are fine.

### Other formatting

- Bullets that all open with a bold phrase ("**Security**: ..."), worse with emojis.
- Characters hard to type on a keyboard: → and curly quotes (“ ”). Use `->` and straight quotes.

## Composition

- Summaries at every level: announcing a section, then recapping it.
- One metaphor repeated throughout the piece.
- Stacked historical analogies: "Apple didn't build Uber. Facebook didn't build Spotify."
- One point restated many ways to add length.
- Duplicated sections or paragraphs, verbatim or reworded.
- Signposted conclusions: "In conclusion", "To sum up", "In summary".
- "Despite these challenges, [optimistic conclusion]": raising problems only to dismiss them.
