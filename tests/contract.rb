require_relative '../lib/score'
require_relative '../lib/timed_lyrics'
require_relative '../lib/stage'
require_relative '../lib/canvas'
require_relative '../lib/editor'
require 'digest'
root=File.expand_path('..',__dir__)
def assert(test,message)
  raise message unless test
end
assert(Score::CUES.first[0]==0 && Score::CUES.last[1]==42, 'duration')
assert(Score::CUES.each_cons(2).all?{|a,b| a[1]==b[0]}, 'cue gaps')
font=File.join(root,'fonts','ChosunGu.TTF')
assert(Digest::SHA256.file(font).hexdigest=='d6fab61a754bc7bfd0e5e4259b3ab4156f0386a0ada0679329a31d130f38da81','original font hash')
mono=ENV.fetch('CODE_TREE_MONO','/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf')
canvas=Canvas.new(mono,font)
stage=Stage.new(canvas)
editor=Editor.new(canvas,stage)
checked=[]
Score::CUES.each do |a,b,m,*|
  fn=stage.method(m)
  node=RubyVM::AbstractSyntaxTree.of(fn)
  assert(fn.source_location[0].end_with?('stage.rb') && node.last_lineno>node.first_lineno,'source indexing')
  t=(a+b)/2
  canvas.fill(0x140e17)
  stage.draw(t)
  editor.draw(t)
  raw=canvas.raw
  assert(raw.byteslice((1149*1080+83)*4,3).bytes==[23,14,20], 'no caption progress line')
  assert(raw.bytesize==1080*1920*4,'raster length')
  assert(raw.byteslice((1400*1080+20)*4,3).bytes==[15,15,15],'grayscale panel')
  rows=(1298..1845).select do |y|
    raw.byteslice((y*1080+67)*4,3).bytes==[196,196,196]
  end
  assert(rows.length==30 && rows.last-rows.first==29,'exactly one active row marker')
  checked << Digest::SHA256.hexdigest(raw)
end
assert(checked.uniq.length==6,'distinct scenes')
timed=TimedLyrics.parse_srt("1\n00:02:02,050 --> 00:02:02,100\nA TEST CAPTION\n")
stage=Stage.new(canvas,timed: timed,song_start: 122)
def caption_region(canvas,stage,t)
  canvas.fill(0x140e17)
  stage.typeset(t)
  canvas.raw.byteslice(1046*1080*4,144*1080*4)
end
before=caption_region(canvas,stage,1.0/30)
active=caption_region(canvas,stage,2.0/30)
after=caption_region(canvas,stage,3.0/30)
assert(before==after && before!=active,'timed text starts on frame 2 and clears on frame 3')
canvas.fill(0x140e17)
stage.typeset(0.5,media_t: 2.0/30)
assert(canvas.raw.byteslice(1046*1080*4,144*1080*4)==active,'song time is independent of artwork clock')
assert(Canvas::CAPTION_RAMP.all? { |ch| ch.bytesize==1 && ch.ascii_only? }, 'strict ASCII ramp')
tile = canvas.ascii_tile('A TEST CAPTION',80,0xffe5d5)
assert(tile && Native.cairo_surface_status(tile).zero?, 'ASCII tile raster')
Native.cairo_surface_destroy(tile)
assert(stage.caption_layout("Short")[0] == 86, 'large text size')
assert(stage.caption_layout("A very long display sentence for our test")[1].size == 2, 'two-line wrap')
canvas.close
puts '6 cue/raster checks and shared timing, font, and panel checks passed'
