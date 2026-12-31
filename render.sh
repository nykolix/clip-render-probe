#!/usr/bin/env bash
# Render the vertical clips listed in config.clips.json from the source video.
#
# Usage: ./render.sh [clip-id ...]
# Needs: yt-dlp, ffmpeg (with libass), jq
#
# Per clip it downloads only the needed span, crops to 9:16, and burns in the
# auto-captions re-timed to the clip's own timeline.

set -euo pipefail

cd "$(dirname "$0")"
cfg=config.clips.json
src_id=$(jq -r .source.videoId "$cfg")

only=("$@")
want() {
  [ ${#only[@]} -eq 0 ] && return 0
  for id in "${only[@]}"; do [ "$id" = "$1" ] && return 0; done
  return 1
}

# YouTube blocks datacenter IPs (GitHub runners included) with "Sign in to
# confirm you're not a bot". A JS runtime + EJS solver is not enough; a signed-in
# cookie jar is. Set YT_COOKIES=/path/to/cookies.txt (Netscape format) to pass it.
# Locally, on a residential IP, no cookies are usually needed.
YTDLP=(yt-dlp --js-runtimes deno)
if [ -n "${YT_COOKIES:-}" ] && [ -s "${YT_COOKIES}" ]; then
  YTDLP+=(--cookies "${YT_COOKIES}")
fi

mkdir -p clips work

# One-time: the whole auto-caption track, as json3, for all clips from this source.
if [ ! -s "work/${src_id}.json3" ]; then
  echo "fetching captions for ${src_id}"
  "${YTDLP[@]}" --skip-download --write-auto-subs --sub-langs en --sub-format json3 \
    -o "work/${src_id}" "https://www.youtube.com/watch?v=${src_id}"
fi

jq -c '.clips[]' "$cfg" | while read -r clip; do
  id=$(jq -r .id <<<"$clip")
  want "$id" || continue

  start=$(jq -r .startSeconds <<<"$clip")
  end=$(jq -r .endSeconds <<<"$clip")
  dur=$((end - start))
  out="clips/${id}.mp4"

  echo "=== ${id}  ${start}s -> ${end}s  (${dur}s)"

  if [ ! -s "work/${id}.mp4" ]; then
    "${YTDLP[@]}" -f "bv*[ext=mp4][height<=1080]+ba[ext=m4a]/mp4" \
      --download-sections "*${start}-${end}" \
      --force-keyframes-at-cuts \
      -o "work/${id}.mp4" "https://www.youtube.com/watch?v=${src_id}"
  fi

  # Auto-captions for the span, shifted to start at 0 and written as ASS.
  jq -r --argjson s "$start" --argjson e "$end" '
    .events
    | map(select(.segs and (.tStartMs >= ($s*1000)) and (.tStartMs < ($e*1000))))
    | map({
        t: ((.tStartMs - ($s*1000)) / 1000),
        d: ((.dDurationMs // 0) / 1000),
        text: ([.segs[].utf8] | join("") | gsub("\\n"; " ") | gsub("^\\s+|\\s+$"; ""))
      })
    | map(select(.text != ""))
    | .[]
  ' "work/${src_id}.json3" > "work/${id}.cues.jsonl"

  python3 - "$id" <<'PY'
import json, sys
id = sys.argv[1]
cues = [json.loads(l) for l in open(f"work/{id}.cues.jsonl") if l.strip()]
head = """[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Sub,Arial,86,&H00FFFFFF,&H000000FF,&H00000000,&H80000000,-1,0,0,0,100,100,0,0,1,6,2,2,70,70,340,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
def t(v):
    h = int(v // 3600); m = int(v % 3600 // 60); s = v % 60
    return f"{h}:{m:02d}:{s:05.2f}"
with open(f"work/{id}.ass", "w") as f:
    f.write(head)
    for c in cues:
        f.write(f"Dialogue: 0,{t(c['t'])},{t(c['t'] + c['d'])},Sub,,0,0,0,,{c['text']}\n")
PY

  ffmpeg -y -loglevel error -i "work/${id}.mp4" \
    -vf "crop=ih*9/16:ih,scale=1080:1920,setsar=1,ass=work/${id}.ass" \
    -c:v libx264 -preset veryfast -crf 20 -c:a aac -b:a 160k \
    -movflags +faststart "$out"

  echo "  wrote $out"
done

echo "done: clips/"
