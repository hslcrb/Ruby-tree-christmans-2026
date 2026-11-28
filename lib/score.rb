module Score
  START = 122.0
  LENGTH = 42.0
  FPS = 30
  # Editorial windows. Reference landmarks are approximate, not lyric timestamps.
  CUES = [
    [0.0,  4.0, :winter_sky,    '01 / WAITING',  'A WINDOW LEFT LIT'],
    [4.0,  9.0, :ruby_tree,     '02 / EMBER',    'THE FIRST EMBER'],
    [9.0, 16.0, :ribbon_turn,   '03 / RETURN',  'A WAY THROUGH THE SNOW'],
    [16.0,24.0, :unwrap_light,  '04 / OPEN',    'THE ROOM WARMS'],
    [24.0,33.0, :star_bloom,    '05 / TOGETHER','THE NIGHT OPENS WIDE'],
    [33.0,42.0, :final_snow,    '06 / AFTER',   'KEEP ONE LIGHT ON']
  ].map(&:freeze).freeze
  def self.at(t)
    CUES.find { |a,b,*| a <= t && t < b } || CUES.last
  end

  def self.clock(t)
    value = ((t + START) * 10 + 0.0001).floor
    format('%02d:%02d.%d', value / 600, value / 10 % 60, value % 10)
  end
end
