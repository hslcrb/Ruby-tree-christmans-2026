# Ruby-tree-christmans-2026

## Christmas Without You · Ruby Code Tree

A silent, unofficial visual study for Ava Max's “Christmas Without You.” Deep burgundy branches, coral lights, an amber garland, and a snowburst sit above the actual Ruby functions that draw them. No song recording, synthesized audio, or lyric text is bundled.

- **Watch:** [GitHub Releases](https://github.com/hslcrb/Ruby-tree-christmans-2026/releases)
- **Code walkthrough:** [한국어 Ruby 코드 해설](docs/RUBY-CODE-EXPLAINED.md)
- **Format:** 42 seconds · 1080 × 1920 · 30 fps · H.264 · video only.
- **Placement:** ASCII stage above (1215 px); grayscale code editor below (705 px).
- **Type:** original Chosun Gulim for the title and captions; DejaVu Sans Mono for particles and code.
- **Timing:** the original release is an editorial animation, not verified vocal synchronization. The updated renderer accepts a local timestamped caption file for the exact recording you use. No audio, lyric lookup, or original lyrics are included.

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

Here `122.000` is an example of a first-frame recording position, not a verified vocal onset. The video remains 42 seconds and silent. SRT honors start and end times; LRC holds each caption until the next timestamp, and an empty timestamp clears it. For embedded LRC offsets, a positive millisecond value advances the captions. Time gaps remain blank. Captions switch at frame boundaries and appear in one or two large lines without any progressive underline or timeline bar. The bottom code panel continues to follow the animation scenes, not the supplied words.

## Preview

![Updated large caption style, using a two-line test phrase rather than song lyrics](docs/timed-layout-preview.jpg)


Original v1.0.0 styling for reference:

![Six decoded frames: ember, ribbon, gifts, star, and snowfall over the grayscale Ruby editor](docs/stills.jpg)

[Development log and cue table](docs/DEVLOG.md)

<details><summary>Original repository note</summary>

# Ruby-tree-christmans-2026
루비 트리 크리스마스 2026

</details>
