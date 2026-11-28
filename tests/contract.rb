require_relative '../lib/score'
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
assert(Score.clock(0)=='02:02.0' && Score.clock(26.5)=='02:28.5', 'offset')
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
  assert(raw.bytesize==1080*1920*4,'raster length')
  assert(raw.byteslice((1400*1080+20)*4,3).bytes==[15,15,15],'grayscale panel')
  rows=(1298..1845).select do |y|
    raw.byteslice((y*1080+67)*4,3).bytes==[196,196,196]
  end
  assert(rows.length==30 && rows.last-rows.first==29,'exactly one active row marker')
  checked << Digest::SHA256.hexdigest(raw)
end
assert(checked.uniq.length==6,'distinct scenes')
canvas.close
puts '6 cue/raster checks and shared timing, font, and panel checks passed'
