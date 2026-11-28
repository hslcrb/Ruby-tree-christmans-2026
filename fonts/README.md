# Local font setup

For the original title and scene lettering, download the [official Chosun Gulim archive](https://fontdown.chosun.com/100/ChosunGu.zip). Extract the unmodified `ChosunGu.TTF` directly into this directory. The renderer does not fetch fonts or fall back to a different display face.

Verify the original (4,972,060 bytes):

```sh
sha256sum fonts/ChosunGu.TTF
# d6fab61a754bc7bfd0e5e4259b3ab4156f0386a0ada0679329a31d130f38da81
```

The monochrome editor uses system DejaVu Sans Mono separately. See the [copyright and source notice](CHOSUNGU-NOTICE.md).
