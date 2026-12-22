---
description: Checklist of common AI writing tells to avoid when writing or editing prose: docs, READMEs, blog posts, PR descriptions, reports. Apply when producing or reviewing any human-facing prose.
---

# AI Writing Tropes to Avoid

Source: [tropes.fyi](https://tropes.fyi) by [ossama.is](https://ossama.is)

When writing or editing prose, avoid the patterns below. Any one of them used once may be fine. The problem is when several appear together or one is used repeatedly. Write like a human: varied, imperfect, specific.

Start with how sentences are built, then look at words and punctuation. A dash or a stray ", and" is usually the trace of a sentence whose clauses were never given a relation, so fix the construction ("Unnamed Clause Joins") and most punctuation tells disappear with it.

---

## Word Choice

### "Quietly" and Other Magic Adverbs

Overuse of "quietly" and similar adverbs to convey subtle importance or understated power. AI reaches for these adverbs to make mundane descriptions feel significant. Also includes: "deeply", "fundamentally", "remarkably", "arguably".

**Avoid patterns like:**
- "quietly orchestrating workflows, decisions, and interactions"
- "the one that quietly suffocates everything else"
- "a quiet intelligence behind it"

### "Delve" and Friends

Used to be the most infamous AI tell. "Delve" went from an uncommon English word to appearing in a staggering percentage of AI-generated text. Part of a family of overused AI vocabulary including "certainly", "utilize", "leverage" (as a verb), "robust", "streamline", and "harness".

**Avoid patterns like:**
- "Let's delve into the details..."
- "Delving deeper into this topic..."
- "We certainly need to leverage these robust frameworks..."

### "Tapestry" and "Landscape"

Overuse of ornate or grandiose nouns where simpler words would do. "Tapestry" is used to describe anything interconnected. "Landscape" is used to describe any field or domain. Other offenders: "paradigm", "synergy", "ecosystem", "framework".

**Avoid patterns like:**
- "The rich tapestry of human experience..."
- "Navigating the complex landscape of modern AI..."
- "The ever-evolving landscape of technology..."

### The "Serves As" Dodge

Replacing simple "is" or "are" with pompous alternatives like "serves as", "stands as", "marks", or "represents". AI avoids basic copulas because its repetition penalty pushes it toward fancier constructions (I've studied this!).

**Avoid patterns like:**
- "The building serves as a reminder of the city's heritage."
- "Gallery 825 serves as LAAA's exhibition space for contemporary art."
- "The station marks a pivotal moment in the evolution of regional transit."

---

## Sentence Structure

### Unnamed Clause Joins

Check this first, sentence by sentence. Most punctuation tells (dashes, middle dots, stray colons) are symptoms of it.

AI strings two complete clauses together without deciding how they relate, then papers over the seam with ", and", a dash, a semicolon or a colon. "And" means "one more thing of the same kind". Used between clauses whose real relation is a contrast, a cause or a condition, it hides the logic the reader needs, so they have to reconstruct it. The model does this because each clause is generated as its own thought and "and" is the cheapest way to keep going.

Test: for every ", and" (or dash, or semicolon) between two full clauses, ask what the second clause is to the first. Then write that relation:

- A contrast gets "but" or "while".
- A consequence gets "so"; a reason gets "because".
- A condition gets "if" or "when", or an imperative: "Put it first and the compiler warns you."
- An explanation of the first clause gets a colon.
- A new point gets its own sentence.
- An aside the reader can skip goes in parentheses, or out of the sentence.

Keep ", and" for real pairs: items of a list, two parallel facts or two parallel instructions ("Use `fold` for everyday code, and write the recursion by hand when the traversal is unusual"). A join that passes as a pair can still hide another tell in one of its halves, most often a sufficiency claim (see "And Nothing Else."), so read each half on its own too.

**Avoid patterns like:**
- "A loop only ends because something changes on each turn, and in Gleam nothing does." (contrast: "but Gleam values never change")
- "A `String` is UTF-8, and indexing it by byte would cut a character in half." (cause: "so indexing it by byte…")
- "The general case has to come last, and the compiler warns you when an arm can never be reached." (condition: "Put it first and the compiler warns you…")
- "Here is the whole thing, and it reads top-down." (new sentence: "Here is the whole thing. Read it top-down.")
- "The fix was simple — restart the worker" (explanation: "The fix was to restart the worker.")

### Negative Parallelism

The "It's not X -- it's Y" pattern, often with an em dash. The single most commonly identified AI writing tell. Man I f*cking hate it. AI uses this to create false profundity by framing everything as a surprising reframe. One in a piece can be effective; ten in a blog post is a genuine insult to the reader. Before LLMs, people simply did not write like this at scale. Includes the causal variant "not because X, but because Y" where every explanation is framed as a surprise reveal, the em-dash dismissal "X -- not Y", and the cross-sentence reframe where the same noun is negated then repositioned: "The question isn't X. The question is Y."

**Avoid patterns like:**
- "It's not bold. It's backwards."
- "Feeding isn't nutrition. It's dialysis."
- "Half the bugs you chase aren't in your code. They're in your head."

### Negation Stacking

Defining something by piling up what it is not. AI lines up two or more negations ("not", "no", "without", "neither") and gets its rhythm from the repetition. Whatever they negate, the shape is the same, and it comes in three variants.

The countdown: negations that build to a reveal, as separate sentences or inside one sentence, with "just", "only" or "but" introducing the real point. It's a false narrowing down to the truth.
- "Not a bug. Not a feature. A fundamental design flaw."
- "Not ten. Not fifty. Five hundred and twenty-three lint violations across 67 files."
- "not recklessly, not completely, but enough"
- "No length and no index, only a pattern."
- "no database, no provider call, just the cookie signature"

The doubled negation: a negation, then ", and no ..." restating it more dramatically, often with a stock idiom ("no looking back", "no turning back", "no excuses", "no shortcuts", "no strings attached") or a vague tag ("and nothing you could increment anyway").
- "No hints here, and no looking back."
- "No setup, and no surprises."
- "No config files, no boilerplate."

The absence pile: describing a thing as a list of what it lacks instead of saying what it does.
- "no `any`, no `as`, no `null` and no implicit conversion"

Test: say what the thing does or is, in a positive sentence. Keep a negation only when the reader expects the missing thing (a TypeScript reader expects `null`), and then name what happens instead: "Gleam has no `null`; a value can only be missing when its type is `Option`." Cut any negation that repeats the one before it or that the next sentence already covers. One justified "no X and no Y" in a piece is fine. In every paragraph it becomes a drumbeat.

### "And Nothing Else."

The finality tag: a sentence that has already made its claim, then closes on a short phrase insisting the claim is complete. The tag adds a drumbeat and no information. Family: "and nothing else", "and nothing more", "nothing more, nothing less", "no more, no less", "and that's it", "that's all", "and only that", "full stop", "period", "end of story". It also shows up as its own fragment after the sentence ("Nothing else.", "That's it.").

The sufficiency variant claims the thing is enough: "is all X needs", "is all it takes", "all you need is", "the only part left", "the rest is details". It hides in short summary lines (blurbs, takeaways, reminders) and in the second half of an ", and" pair, where the pair looks legitimate and the claim gets skipped. It is usually false as well, since whatever the lesson also relied on is left out. Search for these wordings, not only the stock tags, and read every summary line on its own.

Test: delete the tag. If the sentence says the same thing, the tag was decoration. When exclusivity is the actual point, put "only" inside the sentence and name what is excluded, so the reader learns something: "`<>` only joins Strings; an Int has to go through `int.to_string` first."

**Avoid patterns like:**
- "`<>` joins two Strings and nothing else."
- "Annotations are a courtesy to the reader and nothing more."
- "Read the two signatures and nothing else."
- "It does one thing. That's it."
- "The function returns a Result, full stop."
- "A recursive type describes a tree, and one function per precedence level is all a parser needs." (two claims, plus a sufficiency tag: "A recursive type describes a tree. The parser mirrors the precedence levels: one function per level, each calling the one below.")

### "The X? A Y."

Self-posed rhetorical questions answered immediately in the next sentence or clause. The model asks a question nobody was asking, then answers it for dramatic effect. Thinks this is the epitome of great writing.

**Avoid patterns like:**
- "The result? Devastating."
- "The worst part? Nobody saw it coming."
- "The scary part? This attack vector is perfect for developers."

### Anaphora Abuse

Repeating the same sentence opening multiple times in quick succession.

**Avoid patterns like:**
- "They assume that users will pay... They assume that developers will build... They assume that ecosystems will emerge... They assume that..."
- "They could expose... They could offer... They could provide... They could create... They could let... They could unlock..."
- "They have built engines, but not vehicles. They have built power, but not leverage. They have built walls, but not doors."

### Tricolon Abuse

Overuse of the rule-of-three pattern, often extended to four or five. A single tricolon is elegant; three back-to-back tricolons are a pattern recognition failure.

**Avoid patterns like:**
- "Products impress people; platforms empower them. Products solve problems; platforms create worlds. Products scale linearly; platforms scale exponentially."
- "identity, payments, compute, distribution"
- "workflows, decisions, and interactions"

### "It's Worth Noting"

Filler transitions that signal nothing. AI uses these phrases to introduce new points without actually connecting them to the previous argument. Also includes: "It bears mentioning", "Importantly", "Interestingly", "Notably".

**Avoid patterns like:**
- "It's worth noting that this approach has limitations."
- "Importantly, we must consider the broader implications."
- "Interestingly, this pattern repeats across industries."

### Superficial Analyses

Tacking a present participle ("-ing") phrase onto the end of a sentence to inject shallow analysis that says nothing. The model attaches significance, legacy, or broader meaning to mundane facts using phrases like "highlighting its importance", "reflecting broader trends", or "contributing to the development of...".

**Avoid patterns like:**
- "contributing to the region's rich cultural heritage"
- "This etymology highlights the enduring legacy of the community's resistance and the transformative power of unity in shaping its identity."
- "underscoring its role as a dynamic hub of activity and culture"

### False Ranges

Using "from X to Y" constructions where X and Y aren't on any real scale. In legitimate use, "from X to Y" implies a spectrum with a meaningful middle. AI uses it as a fancy way to list two loosely related things. "From innovation to cultural transformation": what's in between???? Nothing!

**Avoid patterns like:**
- "From innovation to implementation to cultural transformation."
- "From the singularity of the Big Bang to the grand cosmic web."
- "From problem-solving and tool-making to scientific discovery, artistic expression, and technological innovation."

---

## Paragraph Structure

### Short Punchy Fragments

Excessive use of very short sentences or sentence fragments as standalone paragraphs for manufactured emphasis. RLHF training has pushed models toward "writing for readability" aimed at the lowest common denominator: one thought per sentence, no mental state-keeping required. It's an inhuman style. No real person writes first drafts this way because it doesn't match how humans think or speak.

**Avoid patterns like:**
- "He published this. Openly. In a book. As a priest."
- "These weren't just products. And the software side matched. Then it professionalised. But I adapted."
- "Platforms do."

### Listicle in a Trench Coat

Numbered or labeled points dressed up as continuous prose. The model writes what is essentially a listicle but wraps each point in a paragraph that starts with "The first... The second... The third..." to disguise the format. Perhaps you told it to stop generating lists and it decided to do this instead... still very common.

**Avoid patterns like:**
- "The first wall is the absence of a free, scoped API... The second wall is the lack of delegated access... The third wall is the absence of scoped permissions..."
- "The second takeaway is that... The third takeaway is that... The fourth takeaway is that..."

---

## Tone

### "Here's the Kicker"

False suspense transitions that promise a revelation but deliver a point that did NOT need the buildup. The model uses these phrases to manufacture drama before an otherwise unremarkable observation LOL. Also includes: "Here's the thing", "Here's where it gets interesting", "Here's what most people miss", "Here's the starting point", "Here's the deal".

**Avoid patterns like:**
- "Here's the kicker."
- "Here's the thing about AI adoption."
- "Here's where it gets interesting."

### "Think of It As..."

The patronizing analogy. AI constantly reaches for "Think of it as..." or "It's like a..." to simplify concepts. The model defaults to teacher mode and assumes the reader needs a metaphor to understand anything. Often produces analogies that are less clear than the original concept.

**Avoid patterns like:**
- "Think of it like a highway system for data."
- "Think of it as a Swiss Army knife for your workflow."
- "It's like asking someone to buy a car they're only allowed to sit in while it's parked."

### "Imagine a World Where..."

The classic AI invitation to futurism. To sell the argument usually begins with "Imagine" followed by a list of wonderful things that will happen if the reader agrees with the premise.

**Avoid patterns like:**
- "Imagine a world where every tool you use -- your calendar, your inbox, your documents, your CRM, your code editor -- has a quiet intelligence behind it..."
- "In that world, workflows stop being collections of manual steps and start becoming orchestrations."

### False Vulnerability

Simulated self-awareness or honesty that reads as performative. The model pretends to break the fourth wall or admit a bias, creating a false sense of authenticity. Real vulnerability is specific and uncomfortable; AI vulnerability is polished and risk-free!!!!

**Avoid patterns like:**
- "And yes, I'm openly in love with the platform model"
- "And yes, since we're being honest: I'm looking at you, OpenAI, Google, Anthropic, Meta"
- "This is not a rant; it's a diagnosis"

### "The Truth Is Simple"

Asserting that something is obvious, clear or simple instead of actually proving it. If you have to tell the reader your point is clear, it very likely isn't. Also includes the dramatic reveal variant: "but none of them is the real story. The real story is...", claiming privileged insight while waving away everything before it.

**Avoid patterns like:**
- "The reality is simpler and less flattering"
- "History is unambiguous on this point"
- "History is clear, the metrics are clear, the examples are clear"

### Grandiose Stakes Inflation

Everything is the most important thing ever. AI inflates the stakes of every argument to world-historical significance. A blog post about API pricing becomes a meditation on the fate of civilization.

**Avoid patterns like:**
- "This will fundamentally reshape how we think about everything."
- "will define the next era of computing"
- "something entirely new"

### "Let's Break This Down"

The pedagogical voice that assumes the reader needs hand-holding. AI defaults to a teacher-student dynamic even when writing for expert audiences. Also includes: "Let's unpack this", "Let's explore", "Let's dive in".

**Avoid patterns like:**
- "Let's break this down step by step."
- "Let's unpack what this really means."
- "Let's explore this idea further."

### Vague Attributions

Attributing claims to unnamed authorities instead of being specific. AI loves to invoke "experts", "observers", "industry reports", and "several publications" without naming anyone. It also inflates the quantity of sources, presenting what one person said as a widely held view, or writing "several publications have cited" when it means two. If you can't name the expert, you don't have a source.

**Avoid patterns like:**
- "Experts argue that this approach has significant drawbacks."
- "Industry reports suggest that adoption is accelerating."
- "Observers have cited the initiative as a turning point."

### Invented Concept Labels

AI clusters invented compound labels that sound analytical without being grounded. It appends abstract problem-nouns (paradox, trap, creep, divide, vacuum, inversion) to domain words ("supervision paradox", "acceleration trap", "workload creep") and uses them as if they're established, rigorously defined terms. They function as rhetorical shorthand: name a thing, skip the argument. Multiple such labels in the same piece is a strong signal of AI slop.

**Avoid patterns like:**
- "the supervision paradox"
- "the acceleration trap"
- "workload creep"

---

## Formatting

### Dashes and Middle Dots

These glyphs are the visible symptom of an unnamed clause join (see "Unnamed Clause Joins" under Sentence Structure). The em dash (—), the en dash (–), the double hyphen (--), the spaced hyphen ( - ) and the middle dot (·) all mark a join where the writer never decided how the two pieces relate. Readers now take them as a sign of AI writing. Swapping the glyph for a comma, a pipe, a colon or ", and" keeps the same structure, so the tell stays. Fix the join with the test in that section, and the punctuation follows.

Lines of separated facts, mostly in UI text, need their own treatment:

- Facts strung on a line with dots usually don't belong together. Ask what each one tells the reader. Drop the one they already get elsewhere, and say the one that matters in words: "0 feeds · this browser" really means "Saved in this browser".
- Facts of different kinds get grouped by kind. "Feed · 2 days ago · 45 min" is a source plus a when-and-how-long phrase, so show the feed name on its own and "2 days ago, 45 min" beside it. In a UI, layout (a gap, a new line) separates better than any glyph.

A separator is fine where it's the convention, such as a page title ("Episode | Feed | Site"). Hyphens inside compound words ("well-known", "read-only") and in number ranges ("pages 10-20") are fine.

**Avoid patterns like:**
- "The problem -- and this is the part nobody talks about -- is systemic."
- "The tinkerer spirit didn't die of natural causes -- it was bought out."
- "Not recklessly, not completely -- but enough -- enough to matter."
- "The fix was simple — restart the worker"
- "Deploys are slow - the cache is cold on every run"
- "Docs · API · Changelog" as a separator line, or "v2.1 · 3 min read" in a byline

### Bold-First Bullets

Every bullet point or list item starts with a bolded phrase or sentence. Extremely common in Claude and ChatGPT markdown output. Almost nobody formats lists this way when writing by hand. It's a telltale sign of AI-generated documentation and blog posts AND README files (especially with emojis).

**Avoid patterns like:**
- "Every single bullet point begins with a bold keyword."
- "**Security**: Environment-based configuration with..."
- "**Performance**: Lazy loading of expensive resources..."

### Unicode Decoration

Use of unicode arrows (->), smart/curly quotes, and other special characters that can't be easily typed on a standard keyboard. Real writers typing in a text editor produce straight quotes and -> or =>. Claude in particular loves the -> arrow. Dashes and middle dots have their own entry above.

**Avoid patterns like:**
- "Input -> Processing -> Output"
- "This leads to better outcomes -> which means higher engagement"
- "\"Smart quotes\" instead of straight \"quotes\" that you'd actually type"

---

## Composition

### Fractal Summaries

"What I'm going to tell you; what I'm telling you; what I just told you", applied at every level of the document. Every subsection gets a summary. Every section gets a summary. The document itself gets a summary.

**Avoid patterns like:**
- "In this section, we'll explore... [3000 words later] ...as we've seen in this section."
- "A conclusion that restates every point already made in the previous 3000 words"
- "And so we return to where we began."

### The Dead Metaphor

Latching onto a single metaphor and beating it into the ground across the entire thing. A human writer would introduce a metaphor, use it then move on. AI will repeat the same metaphor 5-10 times.

**Avoid patterns like:**
- "The ecosystem needs ecosystems to build ecosystem value."
- "Walls and doors used 30+ times in the same article"
- "Every paragraph finds a way to say \"primitives\" again"

### Historical Analogy Stacking

ESPECIALLY COMMON IN TECHNICAL WRITING: Rapid-fire listing of historical companies or tech revolutions to build false authority.

**Avoid patterns like:**
- "Apple didn't build Uber. Facebook didn't build Spotify. Stripe didn't build Shopify. AWS didn't build Airbnb."
- "Every major technological shift -- the web, mobile, social, cloud -- followed the same pattern."
- "Take Spotify... Or consider Uber... Airbnb followed a similar path... Shopify is another example... Even Discord..."

### One-Point Dilution

Making a single argument and restating it in 10 different ways across thousands of words. The model pads a simple thesis to feel "comprehensive" by rephrasing the same idea with different metaphors, examples, and framings. An 800-word argument becomes 4000 words of circular repetition.

**Avoid patterns like:**
- "The same point, restated eight ways across 4000 words."
- "Each section rephrases the thesis with a different metaphor but adds nothing new"

### Content Duplication

Repeating entire sections or paragraphs verbatim within the same piece. This happens when the model loses track of what it has already written, especially in longer pieces. A dead giveaway of unedited AI output. Less common nowadays.

**Avoid patterns like:**
- "The same section appeared twice, word-for-word identical."
- "Paragraph 3 and paragraph 17 are the same sentence reworded"

### The Signposted Conclusion

Explicitly announcing the conclusion with "In conclusion", "To sum up", or "In summary". Competent writing doesn't need to tell you it's concluding. The reader can feel it. AI signals its structural moves because it's following a template, not writing organically.

**Avoid patterns like:**
- "In conclusion, the future of AI depends on..."
- "To sum up, we've explored three key themes..."
- "In summary, the evidence suggests..."

### "Despite Its Challenges..."

The rigid formula where AI acknowledges problems only to immediately dismiss them. Always follows the same beat: "Despite its [positive words], [subject] faces challenges..." then ends with "Despite these challenges, [optimistic conclusion].".

**Avoid patterns like:**
- "Despite these challenges, the initiative continues to thrive."
- "Despite its industrial and residential prosperity, Korattur faces challenges typical of urban areas."
- "Despite their promising applications, pyroelectric materials face several challenges that must be addressed for broader adoption."

---

Remember: any of these patterns used once might be fine. The problem is when multiple tropes appear together or when a single trope is used repeatedly. Write like a human: varied, imperfect, specific.
