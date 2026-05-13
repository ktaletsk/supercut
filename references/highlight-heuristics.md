# Highlight scoring heuristics

How to actually pick the segments. Treat this as a checklist, not a
formula. The goal is a viewer who can't watch the original to come away
with the same takeaways.

## The core question

> If the viewer only sees this 5-minute cut, what would they walk away
> believing about the original?

If the answer is "the speaker had a clear thesis, showed it in action,
and concluded" — you picked well. If the answer is "uh, lots of words
were said" — you picked wrong.

## Signal categories (by content type)

### Workshops / tutorials

| Look for | Cut weight |
|---|---|
| The pitch / framing in the first 5 minutes | High — almost always include |
| The first time a tool/command is shown | High |
| Audience question that exposes a real misunderstanding | Medium-high |
| The speaker stating an opinion ("I think the point is…") | High |
| Live demo where commands are typed and outputs visible | High |
| Wrap-up / "the takeaway is…" | High — almost always include |
| Logistics, intro greetings, "can you hear me", "let me share" | Skip |
| Long Q&A digressions | Sample, don't include in full |

### Meetings

| Look for | Cut weight |
|---|---|
| Agenda call-out | Medium |
| Decision moments ("ok, so we're going with X") | High |
| Action items being assigned | High |
| Status updates from each person | Medium — sample |
| Side conversations | Skip |

### Lectures

| Look for | Cut weight |
|---|---|
| Thesis statement | High |
| 2–3 illustrative examples | High |
| Counter-example or "common mistake" | Medium-high |
| Conclusion | High |

### Interviews / podcasts

| Look for | Cut weight |
|---|---|
| The most personal anecdote | High |
| The strongest opinion stated plainly | High |
| Disagreement / pushback | Medium-high |
| Bio reading / intro | Skip |
| Plugs at the end | Skip |

## Length budgeting

Aim for **5–12 segments**. Fewer than 5 → it's just a chapter. More than
12 → no one has the patience to follow the cuts.

Approximate target distribution:
- 1 opening (15–60 s) — sets context
- 3–8 body segments (30–120 s each) — the meat
- 1 closing (15–45 s) — the takeaway

Total = 90–105% of target length. Coming in 30% under is worse than
coming in 5% over — you're leaving the user wanting context they could
have had.

## Boundary discipline

Each segment **must**:
- Start at the beginning of a sentence (use SRT cue boundaries)
- End at the end of a sentence
- Not cut off the speaker mid-thought
- Not start with "Yeah" or "Right" as a response (start with the next
  full thought instead)

A boundary you should special-case: if the speaker is **demonstrating**
something on screen, give them an extra 2–3 s of lead-in so the viewer
can see the screen state before they start narrating.

## What to skip even when it seems important

- **Setup and connection issues** ("can everyone hear me?", "let me
  share my screen")
- **Bookkeeping** ("ok let me check the time", "we have 10 more minutes")
- **Repeats** — if the speaker says the same thing twice, pick the
  clearer instance
- **Long Q&A on tangential topics** — even if interesting, it dilutes
  the supercut's thesis

## When to push back on the user

If the user asked for a 1-minute cut of a 3-hour talk, tell them:

> A 1-minute cut of a 3-hour talk is going to be either a teaser
> (single quote + 5 visual moments, no context) or false advertising.
> I can do either, or I'd recommend 8–10 minutes for this length of
> source. What would you prefer?

If the user asked you to "skip Q&A" but Q&A is where the speaker
articulates the strongest ideas, tell them — don't silently include it.

## Self-check before cutting

Before invoking ffmpeg, ask yourself:
1. Are my segments in chronological order? (They should be.)
2. Does the first segment establish what this video is about?
3. Does the last segment feel like a conclusion, not a mid-sentence
   stop?
4. If I removed any one segment, would a viewer be confused by the next
   one? (If yes, you have a bridging dependency — either include the
   bridge or pick differently.)
5. Did I respect the length budget?

If all five are yes, cut.
