# frozen_string_literal: true

require_relative '../lib/weighted_pipeline_forecast'
$fail = 0
def check(name, ok)
  puts "#{ok ? 'ok  ' : 'FAIL'} #{name}"
  $fail += 1 unless ok
end
W = WeightedPipelineForecast
csv = "deal,amount,stage\na,10000,discovery\nb,\"20,000\",proposal\nc,50000,commit\nd,5000,mystery\n"
r = W.from_csv(csv, quota: 100_000)
check 'open pipeline sums counted stages', r.open_total == 80_000
check 'weighted forecast', (r.weighted - (1000 + 8000 + 45_000)).abs < 1e-9
check 'unknown stage is listed, not counted', r.unknown == ['mystery']
check 'coverage', (r.coverage - 0.8).abs < 1e-9
check 'gap to quota', (r.gap - 46_000).abs < 1e-9
check 'no quota, no coverage', W.from_csv(csv).coverage.nil?
check 'custom stages', W.parse_stages('a=0.5, b=1') == { 'a' => 0.5, 'b' => 1.0 }
check 'bad probability rejected', (begin; W.parse_stages('a=2'); false; rescue ArgumentError; true; end)
check 'negative amount rejected', (begin; W.forecast([{ 'amount' => '-1', 'stage' => 'commit' }]); false; rescue ArgumentError; true; end)
check 'render mentions weighted forecast', W.render(r).include?('weighted forecast 54000')
exit $fail
