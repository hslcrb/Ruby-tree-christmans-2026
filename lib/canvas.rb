require 'fiddle/import'

module Native
  extend Fiddle::Importer
  dlload 'libcairo.so.2', 'libfreetype.so.6'
  extern 'void* cairo_image_surface_create(int, int, int)'
  extern 'void* cairo_image_surface_get_data(void*)'
  extern 'int cairo_surface_status(void*)'
  extern 'void cairo_surface_flush(void*)'
  extern 'int cairo_surface_write_to_png(void*, char*)'
  extern 'void cairo_surface_destroy(void*)'
  extern 'void* cairo_create(void*)'
  extern 'int cairo_status(void*)'
  extern 'void cairo_destroy(void*)'
  extern 'void cairo_set_source_rgba(void*, double, double, double, double)'
  extern 'void cairo_paint(void*)'
  extern 'void cairo_set_source_surface(void*, void*, double, double)'
  extern 'void cairo_rectangle(void*, double, double, double, double)'
  extern 'void cairo_fill(void*)'
  extern 'void cairo_clip(void*)'
  extern 'void cairo_save(void*)'
  extern 'void cairo_restore(void*)'
  extern 'void cairo_move_to(void*, double, double)'
  extern 'void cairo_translate(void*, double, double)'
  extern 'void cairo_transform(void*, void*)'
  extern 'void cairo_set_font_face(void*, void*)'
  extern 'void cairo_set_font_size(void*, double)'
  extern 'void cairo_show_text(void*, char*)'
  extern 'void cairo_text_extents(void*, char*, void*)'
  extern 'void cairo_show_glyphs(void*, void*, int)'
  extern 'void* cairo_ft_font_face_create_for_ft_face(void*, int)'
  extern 'void cairo_font_face_destroy(void*)'
  extern 'int FT_Init_FreeType(void*)'
  extern 'int FT_New_Face(void*, char*, long, void*)'
  extern 'int FT_Done_Face(void*)'
  extern 'int FT_Done_FreeType(void*)'
  extern 'unsigned int FT_Get_Char_Index(void*, unsigned long)'
end

class Canvas
  WIDTH = 1080
  HEIGHT = 1920
  CAPTION_RAMP = %w[. : + * # @].freeze
  TILE_W = 960
  TILE_H = 144
  TILE_BASE = 108
  def initialize(mono, display)
    raise '64-bit Linux is required' unless Fiddle::SIZEOF_LONG == 8
    @surface = Native.cairo_image_surface_create(1, WIDTH, HEIGHT)
    raise 'Cairo failed to allocate the frame' unless Native.cairo_surface_status(@surface).zero?
    @ctx = Native.cairo_create(@surface)
    raise 'Cairo context failed' unless Native.cairo_status(@ctx).zero?
    @raw = Native.cairo_image_surface_get_data(@surface)
    @ft = pointer_out { |p| Native.FT_Init_FreeType(p) }
    @fonts = {}
    { mono: mono, title: display }.each do |id, path|
      ft = pointer_out { |p| Native.FT_New_Face(@ft, path, 0, p) }
      @fonts[id] = [ft, Native.cairo_ft_font_face_create_for_ft_face(ft, 0)]
    end
    @index = (' '..'~').to_h { |ch| [ch, Native.FT_Get_Char_Index(@fonts[:mono][0], ch.ord)] }
    raise 'The mono font must cover printable ASCII' if @index.value?(0)
    @texts = {}
    @ascii_tiles = {}
  end

  def pointer_out
    slot = Fiddle::Pointer.malloc(Fiddle::SIZEOF_VOIDP)
    raise 'Could not load FreeType font' unless yield(slot).zero?
    slot[0, Fiddle::SIZEOF_VOIDP].unpack1('J')
  end

  def ink(hex, a = 1.0)
    Native.cairo_set_source_rgba(@ctx, ((hex >> 16) & 255) / 255.0,
      ((hex >> 8) & 255) / 255.0, (hex & 255) / 255.0, a)
  end

  def fill(hex)
    ink(hex)
    Native.cairo_paint(@ctx)
  end

  def rect(x, y, w, h, hex, a = 1.0)
    ink(hex, a)
    Native.cairo_rectangle(@ctx, x, y, w, h)
    Native.cairo_fill(@ctx)
  end

  def clip(x, y, w, h)
    Native.cairo_save(@ctx)
    Native.cairo_rectangle(@ctx, x, y, w, h)
    Native.cairo_clip(@ctx)
    yield
  ensure
    Native.cairo_restore(@ctx)
  end

  def face(family, size)
    Native.cairo_set_font_face(@ctx, @fonts.fetch(family)[1])
    Native.cairo_set_font_size(@ctx, size)
  end

  def advance(str, size, family = :title)
    @texts[[str, size, family]] ||= begin
      face(family, size)
      out = Fiddle::Pointer.malloc(48)
      Native.cairo_text_extents(@ctx, str, out)
      out[0, 48].unpack('d6')[4]
    end
  end

  def text(str, x, y, size, hex, family: :mono, align: :left, alpha: 1.0, italic: false)
    return if alpha <= 0.01
    raise "Missing glyph in #{str.inspect}" unless str.codepoints.all? { |cp| Native.FT_Get_Char_Index(@fonts[family][0], cp).positive? }
    face(family, size)
    if align != :left
      w = advance(str, size, family)
      x -= align == :center ? w / 2 : w
    end
    ink(hex, alpha)
    Native.cairo_save(@ctx)
    Native.cairo_translate(@ctx, x, y)
    if italic
      # Cairo y grows downwards. Negative shear leans the top right.
      Native.cairo_transform(@ctx, [1.0, 0, -Math.tan(Math::PI/36), 1.0, 0, 0].pack('d6'))
    end
    Native.cairo_move_to(@ctx, 0.0, 0.0)
    Native.cairo_show_text(@ctx, str)
    Native.cairo_restore(@ctx)
  end

  # The display face is only a mask. The cached tile contains mono ASCII glyphs.
  def ascii_text(str, center_x, baseline, size, rgb)
    tile = @ascii_tiles[[str,size,rgb]] ||= ascii_tile(str,size,rgb)
    Native.cairo_save(@ctx)
    Native.cairo_set_source_surface(@ctx, tile, center_x - TILE_W/2, baseline - TILE_BASE)
    Native.cairo_paint(@ctx)
    Native.cairo_restore(@ctx)
  end

  def ascii_tile(str,size,rgb)
    previous = @ctx
    mask = Native.cairo_image_surface_create(1,TILE_W,TILE_H)
    mask_ctx = Native.cairo_create(mask)
    @ctx = mask_ctx
    fill(0x000000)
    text(str,TILE_W/2,TILE_BASE,size,0xffffff,family: :title,align: :center,italic: true)
    Native.cairo_surface_flush(mask)
    bytes = Native.cairo_image_surface_get_data(mask)[0,TILE_W*TILE_H*4]
    tile = Native.cairo_image_surface_create(0,TILE_W,TILE_H)
    tile_ctx = Native.cairo_create(tile)
    @ctx = tile_ctx
    groups = {}
    0.step(TILE_H-6,6) do |y|
      10.step(TILE_W-15,5) do |x|
        sum = 0
        peak = 0
        6.times do |dy|
          5.times do |dx|
            value = bytes.getbyte(((y+dy)*TILE_W+x+dx)*4)
            sum += value
            peak = value if value > peak
          end
        end
        density = (sum.fdiv(30)*0.58 + peak*0.42)/255
        next if density < 0.075
        ch = CAPTION_RAMP[(density**0.65*(CAPTION_RAMP.size-1)).round]
        stamp(groups,ch,x,y+5,9,rgb,0.54+density*0.46)
      end
    end
    glyphs(groups)
    ok = true
    tile
  ensure
    @ctx = previous
    Native.cairo_destroy(mask_ctx) if mask_ctx
    Native.cairo_surface_destroy(mask) if mask
    Native.cairo_destroy(tile_ctx) if tile_ctx
    Native.cairo_surface_destroy(tile) if tile && !ok
  end

  def stamp(groups, ch, x, y, size, rgb, alpha = 1.0)
    return if alpha <= 0.008 || x < 10 || x > WIDTH - 12 || y < 0 || y > 1215
    shade = (alpha.clamp(0.04, 1) * 16).round
    bin = [size, rgb, shade]
    (groups[bin] ||= String.new(encoding: Encoding::BINARY)) <<
      [@index.fetch(ch), x, y].pack('L!dd')
  end

  def glyphs(groups)
    groups.each do |(size, rgb, shade), data|
      face(:mono, size)
      ink(rgb, shade / 16.0)
      Native.cairo_show_glyphs(@ctx, data, data.bytesize / 24)
    end
  end

  def png(path)
    raise 'PNG write failed' unless Native.cairo_surface_write_to_png(@surface, path).zero?
  end

  def raw
    Native.cairo_surface_flush(@surface)
    @raw[0, WIDTH * HEIGHT * 4]
  end

  def close
    Native.cairo_destroy(@ctx)
    Native.cairo_surface_destroy(@surface)
    @ascii_tiles.each_value { |tile| Native.cairo_surface_destroy(tile) }
    @fonts.each_value { |ft, face| Native.cairo_font_face_destroy(face); Native.FT_Done_Face(ft) }
    Native.FT_Done_FreeType(@ft)
  end
end
