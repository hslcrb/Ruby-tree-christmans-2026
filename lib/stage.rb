class Stage
  PI = Math::PI
  TAU = 2 * PI
  RAMP = %w[. : + * x @]
  RED = [0x451025, 0x861c37, 0xbe3049, 0xf35e68, 0xff9d9c]
  GOLD = [0xdc723f, 0xf8bb73, 0xffdbad, 0xfff2d5]
  CLARET = 0x6c284e
  IVORY = 0xffe5d5

  def initialize(canvas, seed: 1610, timed: nil, song_start: nil)
    @canvas = canvas
    @timed = timed
    @song_start = song_start
    @caption_layouts = {}
    random = Random.new(seed)
    @sky = Array.new(210) { [random.rand(75.0..1001), random.rand(326.0..974), random.rand, random.rand] }
    @snow = Array.new(92) { [random.rand, random.rand, random.rand, random.rand] }
    @tree = Array.new(3950) do
      u = random.rand**0.88
      ring = u * 7 - (u * 7).floor
      rough = random.rand(0.84..1.10)
      [u, random.rand * TAU, rough, ring, random.rand,
       random.rand, random.rand]
    end.sort_by { |p| -p[0] }
    @ribbon = Array.new(630) { |i| i / 630.0 }
    @star = 10.times.map do |i|
      a = -PI / 2 + i * PI / 5
      radius = i.even? ? 35 : 15
      [Math.cos(a)*radius, Math.sin(a)*radius]
    end
  end

  def ease(t)
    t = t.clamp(0, 1)
    t * t * (3 - 2 * t)
  end

  def winter_sky(g, t)
    @sky.each do |x, y, scale, phase|
      glow = 0.24 + 0.21 * Math.sin(t * 0.52 + phase * TAU)
      ch = scale > 0.96 ? '+' : '.'
      size = scale > 0.88 ? 21 : 13
      @canvas.stamp(g, ch, x, y, size, CLARET, glow)
    end
    snowfall(g, t, 0.25)
  end

  def project(x, y, z, spin)
    q = x * Math.sin(spin) + z * Math.cos(spin)
    px = x * Math.cos(spin) - z * Math.sin(spin)
    shape = 985.0 / (985 - q)
    [540 + px * shape, 884 + (y + q * 0.205) * shape, q]
  end

  def ruby_tree(g, t, gain)
    spin = 0.24 + t * 0.29
    @tree.each do |u, a, rough, ring, l, symbol, twinkle|
      r = (17 + 283 * u) * rough * (0.72 + ring * 0.28)
      radius = 500 * u - 503
      x, y, z = project(r*Math.cos(a), radius, r*Math.sin(a), spin)
      front = (z / 340 + 0.58).clamp(0.18, 1)
      branch = 0.64 + 0.36 * ring
      light = (0.48 + l*0.36) * front * branch * gain
      @canvas.stamp(g, RAMP[(symbol*RAMP.size).floor], x, y,
        symbol > 0.88 ? 19 : 14, RED[(l*RED.size).floor], light)
      next unless twinkle > 0.958 && z > -28
      power = (0.55 + 0.45*Math.sin(t*2.4+u*41+a)) * gain
      @canvas.stamp(g, '*', x, y, 22, GOLD[(l*4).floor], power)
      @canvas.stamp(g, '.', x+5, y-8, 28, RED.last, power*0.35)
    end
  end

  def ribbon_turn(g, t, gain)
    spin = 0.24 + t * 0.29
    @ribbon.each do |v|
      u = (v * 0.91 + 0.06)
      a = 25.1 * v + t * 0.07
      r = 14 + u * 280
      x, y, z = project(r*Math.cos(a), 500*u-503, r*Math.sin(a), spin)
      next if z < -10
      pulse = 0.44 + 0.48 * (0.5 + 0.5 * Math.cos(v*138-t*4))
      @canvas.stamp(g, v*100%9<1 ? '+' : '.', x, y, 19,
        GOLD[(v*67).floor%4], pulse*gain)
    end
  end

  def glyph_segment(g, a, b, rgb, alpha, size, ch)
    distance = Math.hypot(a[0]-b[0], a[1]-b[1])
    steps = [(distance / 7.5).ceil, 1].max
    0.upto(steps) do |i|
      u = i.fdiv(steps)
      @canvas.stamp(g, ch, a[0]+(b[0]-a[0])*u,
        a[1]+(b[1]-a[1])*u, size, rgb, alpha)
    end
  end

  def unwrap_light(g, t, gain)
    rise = ease((t-12)/6)
    3.times do |i|
      x = [329, 731, 661][i]
      y = [949, 938, 973][i]
      w = [80, 123, 62][i]
      h = [45, 59, 34][i]
      box = [[x-w/2,y-h], [x+w/2,y-h], [x+w/2,y], [x-w/2,y]]
      box.each_with_index do |p,j|
        glyph_segment(g,p,box[(j+1)%4],RED[3],gain*0.57,14,':')
      end
      glyph_segment(g,[x,y-h],[x,y],GOLD[2],gain*0.78,14,'+')
      lid = y-h-(8+i*3)*rise
      glyph_segment(g,[x-w/2-9,lid+6*rise],[x+w/2+9,lid-8*rise],
        GOLD[1],gain*0.7,15,'=')
      7.times do |j|
        wave = (t*0.16 + j/7.0)%1
        @canvas.stamp(g, '.', x+Math.sin(j*27+t)*20*wave,
          lid-82*wave, 15, GOLD[2], gain*rise*(1-wave))
      end
    end
  end

  def star_bloom(g, t, gain)
    twirl = 0.81 + 0.19*Math.cos(t*1.7)
    j = @star.map { |x,y| [540+x*twirl, 371+y] }
    j.each_with_index do |p,i|
      glyph_segment(g,p,j[(i+1)%10],GOLD[2],gain*0.9,16,'+')
    end
    @canvas.stamp(g,'*',528,387,39,IVORY,gain)
    12.times do |i|
      rot = TAU*i/12 + t*0.07
      6.times do |k|
        d = 31 + k*11 + 5*Math.sin(i + t)
        @canvas.stamp(g,k==3 ? '+' : '.',540+Math.cos(rot)*d,
          371+Math.sin(rot)*d,14,GOLD[1],gain*(1-k/7.0)*0.55)
      end
    end
  end

  def snowfall(g, t, gain)
    @snow.each do |sx,sy,vel,phase|
      y = 325 + ((sy*670 + t*(17+53*vel))%670)
      x = 78 + sx*918 + Math.sin(t*0.73+phase*TAU)*(8+vel*18)
      ch = vel > 0.89 ? '*' : vel > 0.60 ? ':' : '.'
      @canvas.stamp(g,ch,x,y,13+(vel*3).floor*4,
        vel > 0.55 ? IVORY : RED[4], gain*(0.25+vel*0.57))
    end
  end

  def final_snow(g, t, gain)
    snowfall(g, t, gain)
    7.times do |i|
      f = (t*0.37 + i*0.359)%1.0
      a = TAU * i / 7
      length = 80 + 94 * f
      16.times do |k|
        b = TAU*k/16 + t*0.13
        x = 543 + Math.cos(a)*318 + Math.cos(b)*length*f
        y = 641 + Math.sin(a)*228 + Math.sin(b)*length*f
        @canvas.stamp(g,k.even? ? '+' : '.',x,y,16,
          k%3==0 ? IVORY : RED.last,gain*(1-f)**2)
      end
    end
  end

  def draw(t, media_t: t)
    draw_art(t)
    typeset(t, media_t: media_t)
  end

  def draw_art(t)
    g = {}
    @canvas.clip(62, 320, 956, 685) do
      winter_sky(g,t)
      skyline(g,t)
      tree_gain = 0.27 + 0.73*ease((t-0.1)/5.5)
      ruby_tree(g,t,tree_gain)
      ribbon_turn(g,t,0.17 + 0.79*ease((t-3)/7))
      unwrap_light(g,t,ease((t-8)/7))
      star_bloom(g,t,0.26 + 0.72*ease((t-14)/6))
      final_snow(g,t,0.89*ease((t-19)/10))
      @canvas.glyphs(g)
    end
  end

  def skyline(g,t)
    140.times do |i|
      x = 78 + i*6.7
      d = (x-540).abs / 490
      y = 951 + 10*Math.cos(i*0.19)+d*20
      power = 0.09 + 0.21*(0.5+0.5*Math.cos(i*0.51+t))
      @canvas.stamp(g,'.',x,y,15,RED[3],power)
      next if i%3!=0
      @canvas.stamp(g,'-',x,y+17,13,CLARET,power*0.7)
    end
    32.times do |i|
      x = 121+i*27
      @canvas.stamp(g,':',x,930,14,GOLD[0],0.14)
    end
    [-1,1].each do |dir|
      cx=540+dir*337
      21.times do |i|
        x=cx+(i%7-3)*14
        y=620+i/7*78
        @canvas.stamp(g,'.',x,y,16,RED[2],0.21)
      end
    end
  end

  def typeset(t, media_t: t)
    _,_,_,label,caption = Score.at(t)
    c=@canvas
    c.rect(64,76,952,1,0x603643)
    c.rect(64,1008,952,1,0x603643)
    c.rect(64,75,70,2,0xe15968)
    c.rect(1014,76,1,932,0x301e27)
    c.rect(63,76,1,932,0x301e27)
    c.text('FESTIVE STUDIES  /  01',80,54,15,0xe17783)
    c.text('RUBY EDITION',1000,54,15,0xe17783,align: :right)
    c.text('AVA MAX  /  2020 SINGLE',540,119,16,0xf4adab,align: :center)
    c.text('Christmas',540,231,92,0xffe9d8,align: :center,family: :title,italic: true)
    c.text('Without You',540,310,80,0xffb0ab,align: :center,family: :title,italic: true)
    c.text('RUBY + GLYPHS',85,358,13,0xb16d7d)
    c.text('ASCII / 3D',997,358,13,0xb16d7d,align: :right)
    c.text(label,90,1039,14,0xe5838b) unless @timed
    caption = @timed.at((@song_start + media_t) * 1000 + 0.0000001) if @timed
    draw_caption(caption) if caption
  end

  # At most two large, centered lines. Preserve an explicit SRT line break,
  # otherwise split on a word boundary only when it enables a larger size.
  def caption_layout(caption)
    explicit = caption.split("\n")
    words = caption.split
    choices = [explicit]
    if explicit.length == 1
      choices.concat((1...words.size).map { |i| [words.take(i).join(' '),words.drop(i).join(' ')] })
    end
    [86,80,74,68,62,56,50,44,38,34].each do |size|
      fits = choices.select { |lines| lines.size <= 2 &&
        lines.all? { |line| @canvas.advance(line,size) <= 904 } }
      if !fits.empty?
        lines = fits.min_by { |candidate| [candidate.size,candidate.map { |line| @canvas.advance(line,size) }.max] }
        return [size,lines]
      end
    end
    raise 'Caption does not fit: separate it into shorter timed cues (at most two lines)'
  end

  def draw_caption(caption)
    size,lines = @caption_layouts[caption] ||= caption_layout(caption)
    step = size * 1.08
    # Keep the glyphs centered in the clear area between the tree and editor.
    baseline = 1109 + size * 0.32 - (lines.length-1) * step / 2
    lines.each_with_index do |line,i|
      y = baseline + i*step
      @canvas.text(line,541,y+3,size,0x381722,family: :title,align: :center,italic: true)
      @canvas.text(line,540,y,size,IVORY,family: :title,align: :center,italic: true)
    end
  end
end
