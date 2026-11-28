class Editor
  BG=0x0f0f0f
  BAR=0x161616
  ACTIVE=0x282828
  PAPER=0xdfdfdf
  MID=0xacacac
  GRAY=0x888888

  def initialize(canvas, stage)
    @canvas=canvas
    @blocks={}
    @code=File.readlines(File.join(__dir__,'stage.rb'),chomp:true)
    Score::CUES.each do |_,_,name,*|
      fn=stage.method(name)
      ast=RubyVM::AbstractSyntaxTree.of(fn)
      raise "Unindexed method: #{name}" unless ast
      @blocks[name]=[ast.first_lineno,ast.last_lineno]
    end
  end

  def draw(t, frame_number: (t*Score::FPS).round)
    c=@canvas
    a,b,name,label,_=Score.at(t)
    lo,hi=@blocks.fetch(name)
    eligible=(lo..hi).reject { |i| @code[i-1].strip.empty? }
    active=eligible[[(eligible.size*(t-a)/(b-a)).floor,eligible.size-1].min]
    first=[[active-6,lo-3,1].max,@code.size-17].min
    c.rect(0,1215,1080,705,BG)
    c.rect(0,1215,1080,54,BAR)
    c.rect(0,1215,1080,1,0x6a6a6a)
    c.text('01',70,1250,17,GRAY)
    c.text("lib/stage.rb  >>>  #{name}",130,1250,24,0xf1f1f1)
    c.text('RUBY / SOURCE',1008,1249,16,MID,align: :right)
    c.rect(64,1282,952,1,0x303030)
    c.clip(64,1298,952,548) do
      first.upto(first+16) do |num|
        y=1324+(num-first)*31
        code=@code.fetch(num-1)
        is_active=num==active
        if is_active
          c.rect(66,y-22,946,30,ACTIVE)
          c.rect(66,y-22,3,30,0xc4c4c4)
        end
        c.text(format('%03d',num),111,y,18,is_active ? 0xe6e6e6 : GRAY,align: :right)
        color=is_active ? 0xffffff : (num.between?(lo,hi) ? PAPER : MID)
        size=[20.0, 1425.0/[code.size,1].max].min
        c.text(code,141,y,size,color)
      end
    end
    c.rect(0,1857,1080,63,BAR)
    c.rect(64,1857,952,1,0x393939)
    c.text(label+'  /  FRAME '+format('%04d',frame_number),70,1895,17,0xc5c5c5)
    c.text('SCENE CUE | NOT A DEBUG TRACE',1009,1895,17,GRAY,align: :right)
  end
end
