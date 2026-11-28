# Ruby-tree-christmans-2026

## Christmas Without You · Ruby Code Tree

A silent, unofficial visual study for Ava Max's “Christmas Without You.” Deep burgundy branches, coral lights, an amber garland, and a snowburst sit above the actual Ruby functions that draw them. Neither video contains a song recording or synthesized audio. The full-song edit has on-screen captions.

- **Watch:** [GitHub Releases](https://github.com/hslcrb/Ruby-tree-christmans-2026/releases)
- **Code walkthrough:** [한국어 Ruby 코드 해설](docs/RUBY-CODE-EXPLAINED.md)
- **Format:** portrait 1080 × 1920 · 30 fps · H.264 · video only. The original edit is 42 seconds; the full-song edit is 2:49.
- **Placement:** ASCII stage above (1215 px); grayscale code editor below (705 px).
- **Type:** original Chosun Gulim for the title and captions; DejaVu Sans Mono for particles and code.
- **Timing:** the original release is an editorial animation, not verified vocal synchronization. The updated renderer accepts a local timestamped caption file for the exact recording you use. The repository does not contain the audio or a lyrics text file. The full-song video uses the viewer-provided lyric text.

## Run

Use 64-bit Linux with CRuby 3.3+, Cairo, FreeType, DejaVu Sans Mono, and FFmpeg with libx264. No Ruby gems or network access are needed at render time. For a fresh checkout, place the official Chosun Gulim TTF in `fonts/` once; see [font setup](fonts/README.md). `CODE_TREE_MONO` and `FFMPEG` override default tool paths.

```sh
ruby main.rb --list-fonts
ruby main.rb --still 26.5 --out output/star-bloom.png
ruby main.rb --frames 36 --out output/smoke.mp4
ruby main.rb --jobs 6 --out output/christmas-without-you-ruby-1080p30-silent.mp4
ruby tests/contract.rb
```

Pick another local font by putting a supported TTF, OTF, or TTC directly in `fonts/` and passing `--font "Its Name.ttf"`. The font must cover the displayed title and captions; this is not a silent fallback. See [the font notice](fonts/CHOSUNGU-NOTICE.md) for the original file and its checksum.

## Render timed captions

Keep your caption file local. The recording referenced by the project is [Ava Max’s 2020 official audio](https://www.youtube.com/watch?v=L1KEJzfsQEY). Use a UTF-8 LRC or SRT timestamped against your chosen recording; the renderer does not derive vocal timing.

```sh
ruby main.rb --lyrics /path/to/local.srt --song-start 122.000 --out output/timed-video.mp4
ruby main.rb --lyrics /path/to/local.srt --song-start 122.000 --still 1.25 --out output/timed-still.png
ruby tests/timed_lyrics.rb
```

Here `122.000` is an example of a first-frame recording position, not a verified vocal onset. The default cut is 42 seconds and silent; set `--duration` to change the length without stretching the caption timestamps. SRT honors start and end times; LRC holds each caption until the next timestamp, and an empty timestamp clears it. For embedded LRC offsets, a positive millisecond value advances the captions. Time gaps remain blank. Captions switch at frame boundaries and appear in one or two large lines without any progressive underline or timeline bar. The bottom code panel continues to follow the animation scenes, not the supplied words.

### Rebuild the 2:49 version

The video starts at 00:00.000 of the [2020 official audio](https://www.youtube.com/watch?v=L1KEJzfsQEY). Use the supplied 34 plain-text lines in their original order:

```sh
mkdir -p output
ruby scripts/prepare-ava-max-cues.rb /path/to/local-lyrics.txt > output/full.lrc
ruby main.rb --lyrics output/full.lrc --song-start 0 --duration 169 \
  --out output/ava-max-christmas-without-you-ruby-lyrics-1080p30-silent.mp4
```

The [numeric cue table](data/ava-max-2020-cue-times.json) uses the line starts for the 169-second single, not for alternate cuts. Artwork and editor cues scale to the full movie; captions keep the recording clock. Start this silent video and the separate matching recording together at 00:00. Exact playback sync can differ by audio version and player.

## Preview

![Updated large caption style, using a two-line test phrase rather than song lyrics](docs/timed-layout-preview.jpg)


Original v1.0.0 styling for reference:

![Six decoded frames: ember, ribbon, gifts, star, and snowfall over the grayscale Ruby editor](docs/stills.jpg)

[Development log and cue table](docs/DEVLOG.md)

<details><summary>Original repository note</summary>

# Ruby-tree-christmans-2026
루비 트리 크리스마스 2026

</details>

## ASCII lettering

The big song title and all 34 lyric captions are built from printable ASCII characters (`. : + * # @`). The renderer uses the installed Chosun Gulim only for the 5° oblique silhouette. The visible pixels are mono glyph stamps, not the font-outline bitmap. Timing and the 2:49 silent format are unchanged. The lower Ruby code view remains independent of the captions.
