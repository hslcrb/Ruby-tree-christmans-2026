require_relative '../lib/timed_lyrics'
require 'tmpdir'

def assert(ok, what)
  raise what unless ok
end
Dir.mktmpdir do |dir|
  lrc=File.join(dir,'test.lrc')
  File.write(lrc, "\uFEFF[ar:Test]\r\n[offset:+100]\r\n[02:05.0][02:03.100]One\r\n[02:04.20]\r\n[02:06.000]Two\r\n")
  l=TimedLyrics.load(lrc)
  assert(l.at(122_999).nil?, 'early LRC frame')
  assert(l.at(123_000)=='One', 'LRC UTF-8, ordering, repeat and offset')
  assert(l.at(124_099)=='One' && l.at(124_100).nil?, 'LRC clear boundary')
  assert(l.at(124_900)=='One' && l.at(125_900)=='Two', 'cue replaces immediately')
  assert(!l.intersects?(124_100,124_900) && l.intersects?(124_100,124_901), 'window boundaries')
  srt=File.join(dir,'test.srt')
  File.write(srt, "1\n00:02:02,050 --> 00:02:03,200\nOne\nLine two\n\n2\n00:02:04,000 --> 00:02:04,400\nNext\n")
  s=TimedLyrics.load(srt)
  assert(s.at(122_049).nil? && s.at(122_050)=="One\nLine two", 'SRT start and preserved layout')
  assert(s.at(123_199)=="One\nLine two" && s.at(123_200).nil?, 'half-open SRT end')
  assert(s.at(124_000)=='Next' && s.at(124_400).nil?, 'later cue and silence')
  File.write(srt, "1\n00:00:00,000 --> 00:00:02,500\nOne\n\n2\n00:00:01,700 --> 00:00:03,100\nTwo\n")
  begin
    TimedLyrics.load(srt)
    raise 'overlapping SRT not rejected'
  rescue ArgumentError => e
    assert(e.message.include?('overlap'), 'wrong error')
  end
end
puts 'Timed LRC and SRT boundary checks passed'
