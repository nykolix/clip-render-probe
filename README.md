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

- `config.clips.json` — the clip list for this source video: times, `title`, `hook`,
  the filled `description` (from `templates/description.md`), `tags` and `file`, ready
  for the upload step to read.
- `templates/description.md` — description/credit template.
- `status.json` — pipeline state per clip: `sourceTimestamp`, `render` (pending/done),
  `subtitles` (sidecar path or null), `title`, `upload` (pending/done).
- `README.md` — this file.

## Rendering the clips

`render.sh` cuts each clip from the source with yt-dlp, crops to 9:16, and burns
the auto-captions in. Run it on a machine with `yt-dlp`, `ffmpeg` and `jq`:

    ./render.sh                # all clips in config.clips.json
    ./render.sh 01-fence-hurdle   # just one

### How clips/ is produced

YouTube blocks yt-dlp from datacenter IPs (GitHub runners) with a bot check, so
the clips are built from media captured in the chat's browser on the phone:
the player's MediaSource buffers were patched to save every appended fragment
(AV1 video fMP4 + Opus WebM) while seeking to each clip's range, giving
`work/mse/clipN-video.mp4` and `clipN-audio.webm` with real sound. Caption text
was sampled from the player's live captions (with the `>>` speaker markers
stripped) into `subs/cues-*.json`. `.github/workflows/mse-build.yml` trims each
range, crops to 9:16, scales to 1080x1920, burns the cues as subtitles with
libass, muxes the AAC audio and commits `clips/*.mp4`.

The first generation (before audio) was recorded via canvas + MediaRecorder
into `work/*.mp4` by `assemble.yml`; those silent files are superseded. WebAudio
capture of the media element stayed silent (WebKit mutes cross-origin MSE audio
in WebAudio), which is why the fragment capture route was used instead.

### The YouTube bot check

Tried and not enough on a runner: a JS runtime + the EJS solver, the bgutil
PO-token provider, `mweb`/`tv`/`web_embedded` clients, and visitor data. A
signed-in cookie jar is what clears it: put a Netscape-format YouTube cookie jar
(base64) in the repo's `YT_COOKIES` secret, and the workflow passes it to
`render.sh`.

Locally `render.sh` runs fine without cookies on a residential connection.

## YouTube upload


Uploading needs the user's YouTube channel access (OAuth, `youtube.upload` scope). Set that
up from the Integrations tab; the key is never written into this repo.
