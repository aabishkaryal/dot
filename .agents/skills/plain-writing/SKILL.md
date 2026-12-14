---
name: plain-writing
description: Check and tighten text before it goes to people — PR descriptions, commit messages, review replies, Slack, Jira, email, docs. Flags what makes writing read as AI-written (filler, staged openers, not-X-but-Y, forced threes, inflated words, dashes, bold labels, chat leftovers) and rewrites it short and plain. Use when drafting or reviewing anything someone else will read, or when asked to "humanize", "de-AI", "make it sound like me" or "tighten".
---

# Plain writing

Say what happened, what changed, or what you need, in as few words as the reader needs.
Keep the meaning and the facts. Change only how it's said.

## Check for these

**Filler and hedging**
- Openers and closers that say nothing: "Great question", "I hope this helps", "Let me know
  if you have any questions", "In summary", "Overall".
- Signposting: "It's worth noting", "It's important to note", "Notably", "Essentially".
- Stacked hedges: "might potentially", "could possibly help to". Pick one or state it plainly.
- Transitions used as glue: "Moreover", "Furthermore", "Additionally". Usually delete.

**Staging instead of stating**
- "It's not X, it's Y" / "not just X but Y" when nobody said X. State Y.
- A run-up before the point ("Here's the thing:", "The result?"). Lead with the point.
- A one-line dramatic closer or moral at the end. Cut it.

**Rhythm by rule**
- Lists of three by habit. Use the number of items that exist.
- Every sentence the same length or starting the same way.
- Dashes as the connector for everything. Use a full stop, comma or colon. Keep few dashes.

**Inflation**
- Stock words: delve, leverage, robust, seamless, comprehensive, crucial, pivotal, landscape,
  tapestry, realm, showcase, underscore, foster, streamline, elevate, enhance, utilize.
  Use the plain word (use, strong, full, key, show, help, improve) or nothing.
- Inflated significance: "plays a vital role", "stands as a testament", "a game changer".
- "-ing" tails that add fake analysis: "..., highlighting the importance of X".
- Sales tone in technical writing.

**Formatting by rule**
- Headings or bold labels on a short message. A three-sentence Slack reply needs neither.
- Bullets where a sentence reads better, or nested bullets for one idea.
- Emoji as decoration.

**Wrong reader**
- Re-explaining what the reader already knows (their own code, the ticket, the PR diff).
- Describing the document ("This PR introduces...", "This message explains...") instead of
  the change.
- Implementation trivia nobody asked for.

## By message type

- **PR description**: what changes in behaviour and why, in plain words. How to test, if it
  isn't obvious. Risks or follow-ups, if any. No restating the diff file by file.
- **Commit message**: imperative subject under ~60 characters saying what and why. A body
  only when the why isn't obvious.
- **Review reply**: one short line that answers that thread ("Done, renamed to X."). Correct
  only a wrong premise; skip background.
- **Slack, Jira, email**: the ask or the answer in the first line. Only ask what the reader
  alone can answer.

## How to work

1. Read the draft once for what it says. Keep every fact, number, name and caveat.
2. Go through the checks above and fix what applies. Not every hit is a problem: one dash or
   one list of three is fine. Fix patterns, not single words.
3. Read it as the recipient. Cut any sentence they wouldn't miss.
4. Return the rewritten text. If asked to review rather than rewrite, list the problems as
   `quote → fix`, most important first.

Don't make it chatty or add slang to sound human. Plain and specific beats casual.
