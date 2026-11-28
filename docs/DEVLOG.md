# Development log

## A room waiting for someone

The stage starts in wine-dark shadow. An ember wakes inside the tree; an amber ribbon comes around its front as the cone rotates. Presents lift small lids at the foot of the tree. The star and snow are brighter by the last refrain. The closing card leaves a single light on. The six uppercase cards are original editorial titles, not the song's lyrics.

### Timing

This edit uses the last chorus and tag rather than the first hook: the repeat gives the star and snow a second crest, and the ending leaves room for a calmer last shot. The [artist's 2020 official audio](https://www.youtube.com/watch?v=L1KEJzfsQEY) and [Warner Music Japan's discography](https://wmg.jp/ava-max/discography/23731) identify the recording. A [public crowdsourced timing reference](https://www.lyricdown.com/lrc/ava-max-ava-max-christmas-without-you-official-audio-15838453) suggests the final refrain begins near 02:03, repeats around 02:19, and has a final repeat around 02:37. I used those only as approximate structural guides; the timeline was not checked against a licensed recording, and no lyric was copied. Video 00:00 corresponds to song 02:02; the film ends at 02:44.

| Video time | Approx. song clock | On-screen action | Ruby source cue |
| --- | --- | --- | --- |
| 00–04 s | 02:02–02:06 | Low light and a trace of snow | `winter_sky` |
| 04–09 s | 02:06–02:11 | Embers become a three-dimensional tree | `ruby_tree` |
| 09–16 s | 02:11–02:18 | Amber garland rotates through the foreground | `ribbon_turn` |
| 16–24 s | 02:18–02:26 | The gifts open under a rising light | `unwrap_light` |
| 24–33 s | 02:26–02:35 | Five-point star and bright radiating glyphs | `star_bloom` |
| 33–42 s | 02:35–02:44 | Snow and small bursts give way to the last card | `final_snow` |

### How it's drawn

- **Stage.** Ruby seeds 3,950 branch samples, rotates them, projects them with perspective and gives front-facing glyphs stronger lighting. A red density ramp and shallow branch rings keep the silhouette dimensional rather than just stacking flat triangular rows. Gold lights and the helical ribbon use the same projection. Star outlines and box edges are sampled into printable character positions; no SVG or raster figure is placed behind the character art. The dimmer halo uses nearby sparse glyphs, not the reference engine's Gaussian bloom.
- **Lettering.** Chosun Gulim is opened directly through FreeType. Titles shear about 5° around a horizontal baseline. A small offscreen mask for each original scene caption is sampled into 4-pixel cells; the mean plus a local peak keeps thin strokes visible. The mask itself never reaches the final frame. All visible caption points are rendered as printable glyphs. The original TTF matches the upstream redistribution notice hash and is not altered.
- **Editor.** CRuby's AST supplies the exact method bounds of `lib/stage.rb`. Cue progress drives one active row. It is a source view, not a debugger trace. The code layout uses grayscale; no stage colors enter the editor. Lines are scaled to fit their fixed cell area rather than cut at the right edge.
- **Encoding.** Ruby renders every frame; Cairo and FreeType rasterize glyphs, and FFmpeg only encodes and joins the picture. Equal render segments are written by independent Ruby processes to temporary MP4s, then concatenated without re-encoding. No audio stream is created.
- **Warm-up.** A single still exposed that a very low caption opacity made cue transitions too dim; the caption now keeps a visible minimum and uses character cells rather than solid lettering. A 36-frame parallel smoke encode checked the RGB byte order, joining order, and frame count before the full export.

Reference: [Code Tree Video Production Prompt](https://github.com/hslcrb/must-have-love-ascii/blob/main/docs/CODE-TREE-PROMPT.md).


## 2차 · 진행선 제거와 사용자 타임코드 지원

이전 릴리즈의 02:02는 편집 기준점이었다. 원곡 보컬을 음절 또는 가사 줄 단위로 검증한 시각이 아니므로 이번 업데이트에서는 노래 시계를 화면에서 빼고, 커지는 자막을 중심으로 단순화했다. 기존 ASCII 트리와 무채색 Ruby 코드 편집기는 유지했다. 자막은 타임라인 진행선과 독립적이며, 한두 줄을 실제 폭에 맞춰 가운데 크게 표시한다.

로컬 LRC·SRT parser는 녹음 시각을 밀리초로 보존하고 30fps 프레임 샘플에 매핑한다. SRT 공백·명시 종료, LRC 공백용 타임스탬프, 중복/중첩 입력을 각각 테스트했다. 테스트 문구는 원곡 가사가 아니다. 이 업데이트는 원곡 가사나 녹음을 새로 담았다는 뜻이 아니며, 2020년 공식 녹음에 맞는 사용자 타임코드가 있을 때만 그 데이터로 최종 렌더할 수 있다.

검증: 1080×1920 H.264 무음 테스트 영상 90프레임을 모두 디코딩했다. 합성 SRT를 넣은 구간이 프레임 6–29와 33–83에 정확히 나타나고, 나머지 프레임에는 자막이 없는 것을 디코딩한 픽셀로 검사했다. 미리보기 스틸은 별도의 테스트 문구이며 노래의 가사가 아니다.


## 3차 · 34줄 전곡판

제공받은 34줄의 원문을 수정하지 않고 사용했다. 169초 싱글을 대상으로 [LRCLIB #3400393](https://lrclib.net/api/get/3400393)의 줄 순서를 원문과 대조하고 시작 타임코드를 사용했다. [싱글의 별도 타임코드 #970100](https://lrclib.net/api/get/970100)의 아웃트로 공백 시각으로 마지막 자막을 지운다. 두 자료의 시작 시각을 평균하거나 여러 버전의 행을 섞지 않았다. 초 단위로 분할한 렌더는 일정한 30fps를 유지한다. 가사의 녹음 시각에는 미술 장면을 늘린 배율을 적용하지 않는다. Git에는 숫자 시각표와 로컬 입력 도구만 두며 원곡 음원은 영상·릴리즈에 넣지 않는다. 자막 렌더 시각 검증과 원곡 보컬의 별도 청음 검증은 구별한다.

전곡판의 5,070개 영상 타임스탬프가 30fps 간격을 유지함을 확인했다. 34개 시작 시각 및 최종 지움의 전후 70프레임을 디코드해 시각표에 해당하는 렌더 글리프와 대조했다. 1080×1920, H.264, 169.000초, 오디오 트랙 없음. 이는 보컬 음절을 별도 분석한 결과는 아니다.

## 4차 · v1.1.0 전곡 릴리즈와 싱크 검증 기록

발행: **2026-11-28 15:59:55 KST** · [v1.1.0 전곡판](https://github.com/hslcrb/Ruby-tree-christmans-2026/releases/tag/v1.1.0) · [렌더 소스](https://github.com/hslcrb/Ruby-tree-christmans-2026/commit/9b963271f09e6346b4611454f3f67bad791d5ae6). [v1.0.0](https://github.com/hslcrb/Ruby-tree-christmans-2026/releases/tag/v1.0.0)의 42초 편집판과 에셋은 교체하지 않았다.

### 어떤 문제를 고쳤나

첫 영상은 마지막 후렴을 상상한 42초 시각 편집판이었다. 02:02라는 편집 기준점과 직접 쓴 장면 문구가 실제 가사 타이밍을 대신할 수는 없었다. 이후 진행선과 노래 시계를 없애고, 가사를 가운데 한두 줄로 크게 표시하도록 바꿨다. 짧은 합성 자막으로 시작·종료부터 확인한 뒤, 호세가 준 34줄을 한 줄도 바꾸지 않고 전곡판에 넣었다. 아래 무채색 편집기는 여전히 화면을 그리는 실제 Ruby 소스를 보여 준다. 편집기의 줄 강조는 가사와 연동하지 않는다.

### 왜 시계를 둘로 나눴나

42초에 맞춰져 있던 트리와 소스 보기의 장면을 169초로 늘리면서 자막까지 같은 배율로 늘리면 후반부 타이밍이 밀린다. 그래서 예술 장면은 `영상 초 × 42 / 169`, 가사는 `녹음 시작 시각 + 영상 초`를 읽는다. 이번판의 녹음 시작 시각은 0이다. 자막은 한 줄의 시작을 포함하고 구간 종료는 포함하지 않는다. 마지막 가사는 아웃트로 공백 지점 02:43.04에서 지운다.

```mermaid
flowchart LR
  A[영상 프레임 번호] --> B[30fps 영상 시각]
  B --> C[장면 시각으로 환산]
  C --> D[ASCII 트리와 Ruby 코드]
  B --> E[싱글 시각표에서 현재 줄 조회]
  F[사용자가 제공한 34줄] --> E
  E --> G[큰 가사 자막]
  D --> H[무음 H.264]
  G --> H
```

### 어떤 증거로 확인했나

| 검사 | 결과 |
| --- | --- |
| 시작 시각 자료 | 169초 싱글의 [줄 시각표](https://www.lyricdown.com/lrc/ava-max-christmas-without-you-3400393)와 제공 텍스트를 순서대로 대조해 34줄 모두 대응했다. 다른 시각표의 줄 시작을 평균하지 않았다. |
| 프레임 시각 | 169.000초, 5,070프레임, 30fps 일정 간격. |
| 화면 전환 | 가사 시작 34곳과 마지막 자막이 지워지는 1곳의 각 앞뒤 프레임, 총 70장을 영상에서 직접 디코딩했다. 예상 글자 영역과 실제 영역의 겹침 비율은 최저 98.25%였다. 이 수치는 글자 영역 비교이며 보컬 싱크 정확도 점수가 아니다. |
| 업로드 파일 | 1080×1920 H.264, 69,367,705바이트, 오디오 트랙 없음. 로컬 SHA-256 `15406ff4c9af48a016d4b6339e1588ef455d571e03b8f918b42127466dc4c822`가 GitHub 에셋과 일치했다. |
| 별도 청음 대조 | 공식 음원을 재생하면서 각 줄의 실제 첫 음절과 자막 프레임을 직접 비교하지는 않았다. 이번 검증은 공개 타임코드에서 영상 프레임으로 정확하게 옮겼는지를 다룬다. |

[2020 공식 음원](https://www.youtube.com/watch?v=L1KEJzfsQEY)과 영상은 각각 00:00에서 함께 시작한다. 리믹스나 앞부분이 다르게 편집된 음원은 이 시각표의 대상이 아니다. Git에는 [숫자 시각표](../data/ava-max-2020-cue-times.json)와 [로컬 입력 도구](../scripts/prepare-ava-max-cues.rb)만 저장했다.

## 5차 · 머스트 헤브 러브의 글자 찍는 방식으로 교정

전곡판에서 가사 크기를 올렸지만 제목과 가사를 일반 서체 획으로 그린 것이 문제였다. [참고 구현](https://github.com/hslcrb/must-have-love-ascii/blob/main/src/must_have_love_ascii/ascii_lyrics.py)처럼 글꼴은 기울어진 글자 모양을 채취하는 데만 사용하고, 출력은 문자 격자로 다시 찍는다. 이 Ruby판에서는 5×6픽셀 셀을 샘플링하고 셀의 농도에 따라 7비트 ASCII 기호 `. : + * # @`를 사용한다. 따뜻한 아이보리 가사와 두 줄 배치, 검회색 편집기, 진행선 없는 화면을 보존했다. 스틸을 확대해 기호가 실제로 보이는지 확인했다.

가사 원문, 34개 시작 시각, 마지막 지움 시각과 30fps는 변경하지 않았다. 트리·가사 타이밍을 따로 검증하는 기존 테스트와 ASCII 기호 범위 테스트를 통과했다. 이 작업은 새 줄 시각표나 원곡 보컬 분석이 아니라, 같은 시각표의 화면 표시 변경이다.

전곡을 다시 렌더하고 5,070개 30fps 타임스탬프, 34개 시작과 마지막 지움 전후의 70개 디코드 프레임, 오디오 트랙 부재를 검사했다. 가장 낮은 글리프 마스크 겹침은 91.59%였으며 이 수치는 압축 후 문자 픽셀의 비교다. 원곡을 듣고 확인한 보컬 시각의 정확도 수치는 아니다. [v1.2.0 ASCII 전곡판](https://github.com/hslcrb/Ruby-tree-christmans-2026/releases/tag/v1.2.0)의 파일 SHA-256은 `781dd0788896f1c761c08fabaf3b45b051226dd5086805c82b9f3ba8931b6728`이다.
