# CaseOh Clip Factory

Turn a long MoreCaseOh / CaseOh react video into short vertical clips with burned-in
subtitles, ready to upload to YouTube Shorts.

Pipeline: **find the moments** -> **capture 9:16 clip with subtitles** -> **generate title /
description / tags** -> **upload to YouTube**.

---

## Source video for this run

| | |
|---|---|
| Video ID | `8q2mzdpIFYQ` |
| Title | CaseOh Reacts To The Dumbest Driving Fails |
| Channel | MoreCaseOh (2.87M subs) |
| Length | 35:11 (2111 s) |
| Views / likes | 1.8M / 30.6K |
| Uploaded | ~2 months before this run |
| Captions | English auto-generated only. No human-written subs. |

Commenters point at these timestamps as the best bits, so they are the shortlist to cut from:

- 1:39 — "bro sounded like a baby goat"
- 3:40 — driver signalling ahead to stop (steering wheel locked, car off)
- 3:46 — same beat, clarified by another commenter
- 6:20 — woman filming someone's car getting hit
- 9:18 / 9:19 — the fence hurdle
- 17:45 — oxygen tank / pool "no diving"
- 18:26 — "that's a federal crime"
- 26:52 — "What happened?" after a crash
- 32:50 — gas station checkout hit

The three strongest on reaction + story: **9:18 (fence hurdle)**, **26:52 ("what happened")**,
**32:50 (gas station)**. Comments are not a substitute for watching, they are just the map.

---

## How a clip gets made

1. **Pick a moment** from the timestamps above (or a fresh one).
2. **Cut** 20-40 s around it, 9:16, centred on CaseOh's face/gesture.
3. **Subtitles** from the auto-caption track, re-timed to the clip, burned in.
4. **Metadata** written by `templates/description.md`.
5. **Upload** as a Short (vertical, under 3 minutes).

## Files

- `config.clips.json` — the clip list for this source video (times, titles, hooks).
- `templates/description.md` — description/credit template.
- `README.md` — this file.

## YouTube upload

Uploading needs the user's YouTube channel access (OAuth, `youtube.upload` scope). Set that
up from the Integrations tab; the key is never written into this repo.
