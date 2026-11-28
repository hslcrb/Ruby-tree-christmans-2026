require 'json'
abort 'Usage: ruby scripts/prepare-ava-max-cues.rb local-lyrics.txt > local-timed.lrc' unless ARGV.length == 1
source=File.read(ARGV.fetch(0),encoding:'UTF-8').delete_prefix("\uFEFF")
abort 'Save the supplied plain lyrics as UTF-8' unless source.valid_encoding?
rows=source.lines(chomp:true).reject { |line| line.strip.empty? }
ref=JSON.parse(File.read(File.join(__dir__,'..','data','ava-max-2020-cue-times.json')))
starts=ref.fetch('cue_starts_ms')
abort "The local input must contain exactly #{starts.length} lines, one per published cue" unless rows.length==starts.length
def stamp(ms)
  format('[%02d:%02d.%02d]',ms/60_000,ms/1000%60,ms/10%100)
end
starts.zip(rows).each { |ms,line| puts stamp(ms)+line }
puts stamp(ref.fetch('clear_caption_ms'))
