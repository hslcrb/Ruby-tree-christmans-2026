# Ruby-tree-christmans-2026

## Christmas Without You · Ruby Code Tree

A silent, unofficial visual study for Ava Max's “Christmas Without You.” Deep burgundy branches, coral lights, an amber garland, and a snowburst sit above the actual Ruby functions that draw them. No song recording, synthesized audio, or lyric text is bundled.

- **Watch:** [GitHub Releases](https://github.com/hslcrb/Ruby-tree-christmans-2026/releases)
- **Code walkthrough:** [한국어 Ruby 코드 해설](docs/RUBY-CODE-EXPLAINED.md)
- **Format:** 42 seconds · 1080 × 1920 · 30 fps · H.264 · video only.
- **Placement:** ASCII stage above (1215 px); grayscale code editor below (705 px).
- **Type:** original Chosun Gulim for the title and the scene-lettering masks; DejaVu Sans Mono for particles and code.
- **Suggested alignment:** start a separate authorized copy of the [2020 official audio](https://www.youtube.com/watch?v=L1KEJzfsQEY) at about **02:02** when this video starts. The on-screen song clock marks that editorial offset, not verified vocal synchronization.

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

## Preview

![Six decoded frames: ember, ribbon, gifts, star, and snowfall over the grayscale Ruby editor](docs/stills.jpg)

[Development log and cue table](docs/DEVLOG.md)

<details><summary>Original repository note</summary>

# Ruby-tree-christmans-2026
루비 트리 크리스마스 2026

</details>
