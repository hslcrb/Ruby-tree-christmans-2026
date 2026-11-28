require_relative 'lib/canvas'
require_relative 'lib/score'
require_relative 'lib/timed_lyrics'
require_relative 'lib/stage'
require_relative 'lib/editor'
require 'fileutils'
require 'optparse'
require 'tmpdir'
require 'etc'

ROOT=File.expand_path(__dir__)
FONT_DIR=File.join(ROOT,'fonts')
o={out:File.join(ROOT,'output','christmas-without-you-ruby.mp4'),
   font:'ChosunGu.TTF', duration: Score::LENGTH.to_i, jobs: [Etc.nprocessors,6].min}
parser=OptionParser.new do |p|
  p.banner='Usage: ruby main.rb [--still SEC] [--out PATH] [--jobs N]'
  p.on('--out PATH') { |v| o[:out]=v }
  p.on('--still SEC',Float) { |v| o[:still]=v; o[:out]=File.join(ROOT,'output','still.png') if o[:out].end_with?('christmas-without-you-ruby.mp4') }
  p.on('--lyrics PATH', 'Local UTF-8 LRC or SRT on the recording clock') { |v| o[:lyrics]=v }
  p.on('--song-start SEC', Float, 'Recording timestamp of the first frame') { |v| o[:song_start]=v }
  p.on('--duration SEC', Integer, 'Video duration in whole seconds (default 42)') { |v| o[:duration]=v }
  p.on('--font NAME') { |v| o[:font]=v }
  p.on('--list-fonts') { puts Dir.children(FONT_DIR).grep(/\.(ttf|otf|ttc)\z/i).sort; exit }
  p.on('--jobs N',Integer) { |v| o[:jobs]=v.clamp(1,12) }
  p.on('--frames N',Integer) { |v| o[:frames]=v }
  p.on('--help') { puts p; exit }
end
parser.parse!
abort 'Duration must be from 1 to 600 seconds' unless (1..600).cover?(o[:duration])
max_frames = o[:duration] * Score::FPS
abort 'Frame limit must be between 1 and the full video frame count' if o[:frames] && !(1..max_frames).cover?(o[:frames])
if o[:lyrics] || o.key?(:song_start)
  abort 'Use --lyrics PATH and --song-start SEC together (seconds on the recording clock)' unless
    o[:lyrics] && o[:song_start]&.finite? && o[:song_start] >= 0
  begin
    o[:timed] = TimedLyrics.load(o[:lyrics])
    first = o[:song_start] * 1000
    abort 'No caption overlaps this video window; check --song-start and the chosen recording' unless
      o[:timed].intersects?(first, first + o[:duration] * 1000)
  rescue ArgumentError, SystemCallError => e
    abort "Caption input: #{e.message}"
  end
end
font=File.join(FONT_DIR,o[:font])
abort 'Choose a real TTF, OTF, or TTC directly within fonts/' unless o[:font]==File.basename(o[:font]) &&
  /\.(ttf|otf|ttc)\z/i.match?(font) && File.file?(font) && File.dirname(File.realpath(font))==File.realpath(FONT_DIR)
mono=ENV.fetch('CODE_TREE_MONO','/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf')
abort "Monospace font missing; set CODE_TREE_MONO: #{mono}" unless File.file?(mono)
FileUtils.mkdir_p(File.dirname(File.expand_path(o[:out])))

def prepare(mono,font,timed,song_start)
  c=Canvas.new(mono,font)
  stage=Stage.new(c, timed: timed, song_start: song_start)
  [c,stage,Editor.new(c,stage)]
end

def frame(c,stage,editor,t,duration)
  animation_t = t * Score::LENGTH / duration
  c.fill(0x140e17)
  stage.draw(animation_t, media_t: t)
  editor.draw(animation_t, frame_number: (t * Score::FPS).round)
end

if o[:still]
  abort 'Still position must be within the video' unless (0...o[:duration]).cover?(o[:still])
  c,stage,editor=prepare(mono,font,o[:timed],o[:song_start])
  frame(c,stage,editor,o[:still],o[:duration])
  c.png(o[:out])
  c.close
  puts o[:out]
  exit
end

ffmpeg=ENV.fetch('FFMPEG','ffmpeg')
count=o[:frames]||max_frames
groups=(0...count).each_slice((count.fdiv(o[:jobs] * Score::FPS)).ceil * Score::FPS).to_a
Dir.mktmpdir('code-tree-chunks') do |tmp|
  pids=groups.each_with_index.map do |indices,i|
    fork do
      c,stage,editor=prepare(mono,font,o[:timed],o[:song_start])
      cmd=[ffmpeg,'-v','error','-nostdin','-f','rawvideo','-pixel_format','bgr0',
        '-video_size','1080x1920','-framerate','30','-i','-','-an',
        '-c:v','libx264','-threads','1','-preset','veryfast','-crf','18',
        '-pix_fmt','yuv420p','-g','60','-movflags','+faststart',
        File.join(tmp,"part#{i}.mp4")]
      IO.popen(cmd,'wb') do |pipe|
        indices.each do |index|
          frame(c,stage,editor,index.fdiv(Score::FPS),o[:duration])
          pipe.write(c.raw)
        end
      end
      result=$?.success?
      c.close
      warn "Segment #{i+1}/#{groups.length}: #{indices.length} frames"
      exit(result ? 0 : 1)
    end
  end
  statuses=pids.map { |pid| Process.wait2(pid)[1] }
  abort 'At least one render segment failed' if statuses.any? { |s| !s.success? }
  manifest=File.join(tmp,'concat.txt')
  File.write(manifest,groups.each_index.map { |i| "file 'part#{i}.mp4'" }.join("\n")+"\n")
  ok=system(ffmpeg,'-v','error','-nostdin','-y','-f','concat','-safe','1','-i',manifest,
    '-map','0:v:0','-c','copy','-an','-movflags','+faststart',o[:out])
  abort 'Final concatenation failed' unless ok
end
puts o[:out]
