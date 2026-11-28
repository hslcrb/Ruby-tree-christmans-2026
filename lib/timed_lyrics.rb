# Local, user-supplied captions. No lookup, transcriptions or network access.
class TimedLyrics
  Cue = Struct.new(:start_ms, :end_ms, :text, keyword_init: true)
  LRC_STAMP = /\[(\d{1,4}):([0-5]\d)(?:[.:](\d{1,3}))?\]/
  SRT_STAMP = /(\d{2,}):([0-5]\d):([0-5]\d)[,.](\d{3})/

  def self.load(path)
    raise ArgumentError, 'Caption input exceeds 128 KiB' if File.size(path) > 131_072
    source = File.binread(path).force_encoding(Encoding::UTF_8)
    raise ArgumentError, 'Save captions as UTF-8' unless source.valid_encoding?
    source = source.delete_prefix("\uFEFF").gsub(/\r\n?/, "\n")
    raise ArgumentError, 'Unexpected control character in captions' if source.match?(/[\x00-\x08\x0b\x0c\x0e-\x1f]/)
    case File.extname(path).downcase
    when '.lrc' then parse_lrc(source)
    when '.srt' then parse_srt(source)
    else raise ArgumentError, 'Use a UTF-8 .lrc or .srt file'
    end
  end

  def self.parse_lrc(source)
    offset = Integer(source[/^\s*\[offset:\s*([+-]?\d+)\s*\]\s*$/i,1] || '0', 10)
    starts = source.lines.flat_map do |raw|
      row = raw.strip
      positions = []
      while (m = LRC_STAMP.match(row)) && m.begin(0).zero?
        minutes, seconds, fraction = m.captures
        positions << (minutes.to_i * 60_000 + seconds.to_i * 1000 +
          fraction.to_s.ljust(3, '0').to_i - offset)
        row = row[m.end(0)..]
      end
      raise ArgumentError, 'Invalid LRC timestamp' if positions.empty? && row.match?(/\A\[\d/)
      positions.map { |ms| [ms, row.strip] }
    end.sort_by(&:first)
    unless starts.each_cons(2).all? { |a,b| a[0] < b[0] }
      raise ArgumentError, 'LRC contains duplicate times; keep a single caption at each time'
    end
    new(starts.each_with_index.filter_map do |(start, line), i|
      next if line.empty? # A time with no caption clears the preceding line.
      Cue.new(start_ms: start, end_ms: starts[i+1]&.first, text: line)
    end)
  end

  def self.parse_srt(source)
    rows = source.strip.split(/\n[ \t]*\n+/).map.with_index(1) do |block, i|
      timing, *lines = block.lines(chomp: true).drop_while { |line| line.strip.match?(/\A\d+\z/) }
      m = /\A\s*#{SRT_STAMP}\s+-->\s+#{SRT_STAMP}\s*\z/.match(timing.to_s)
      raise ArgumentError, "Invalid SRT time at block #{i}" unless m && !lines.empty?
      start_at, stop_at = m.captures.each_slice(4).map do |fields|
        h,mn,s,ms = fields.map(&:to_i)
        ((h*60+mn)*60+s)*1000+ms
      end
      raise ArgumentError, "SRT cue #{i} must end after it starts" unless start_at < stop_at
      Cue.new(start_ms: start_at, end_ms: stop_at, text: lines.map(&:strip).reject(&:empty?).join("\n"))
    end.sort_by(&:start_ms)
    raise ArgumentError, 'SRT cues overlap; use one caption at a time' unless
      rows.each_cons(2).all? { |a,b| a.end_ms <= b.start_ms }
    new(rows)
  end

  def initialize(cues)
    raise ArgumentError, 'No timed captions found' if cues.empty?
    raise ArgumentError, 'Use plain text, with at most 160 characters per caption' if
      cues.any? { |cue| cue.text.empty? || cue.text.size > 160 || cue.text.include?("\t") }
    @cues = cues.each { |c| c.text.freeze; c.freeze }.freeze
  end

  def at(ms)
    i = @cues.bsearch_index { |c| c.start_ms > ms } || @cues.length
    return if i.zero?
    cue = @cues[i-1]
    cue.text if !cue.end_ms || ms < cue.end_ms
  end

  def intersects?(start_ms, end_ms)
    @cues.any? { |c| c.start_ms < end_ms && (!c.end_ms || start_ms < c.end_ms) }
  end
end
