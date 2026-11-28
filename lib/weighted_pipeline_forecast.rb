# frozen_string_literal: true

require 'csv'

# Weighted pipeline forecast: each open deal counts at the probability of its stage.
# Also reports pipeline coverage (open pipeline / quota) when a quota is given.
module WeightedPipelineForecast
  VERSION = '1.0.0'
  DEFAULT_STAGES = { 'discovery' => 0.10, 'proposal' => 0.40, 'negotiation' => 0.70, 'commit' => 0.90 }.freeze
  Result = Struct.new(:open_total, :weighted, :by_stage, :unknown, :coverage, :gap, keyword_init: true)

  module_function

  # "discovery=0.1,proposal=0.4" -> { 'discovery' => 0.1, 'proposal' => 0.4 }
  def parse_stages(text)
    text.split(',').to_h do |pair|
      name, p = pair.split('=', 2)
      raise ArgumentError, "stage needs name=probability: #{pair.inspect}" if p.nil?
      prob = Float(p)
      raise ArgumentError, "probability must be between 0 and 1: #{pair.inspect}" unless prob.between?(0, 1)
      [name.strip.downcase, prob]
    end
  end

  # deals: array of hashes with 'amount' and 'stage'. Stages not in the table are listed in unknown and not counted.
  def forecast(deals, stages = DEFAULT_STAGES, quota: nil)
    by = Hash.new { |h, k| h[k] = { count: 0, amount: 0.0, weighted: 0.0 } }
    unknown = []
    deals.each do |d|
      stage = d['stage'].to_s.strip.downcase
      amount = Float(d['amount'].to_s.delete(',').strip)
      raise ArgumentError, 'amount cannot be negative' if amount.negative?
      p = stages[stage]
      if p.nil?
        unknown << stage unless unknown.include?(stage)
        next
      end
      b = by[stage]
      b[:count] += 1
      b[:amount] += amount
      b[:weighted] += amount * p
    end
    open_total = by.values.sum { |b| b[:amount] }
    weighted = by.values.sum { |b| b[:weighted] }
    cov = quota && quota.positive? ? open_total / quota : nil
    gap = quota ? quota - weighted : nil
    Result.new(open_total: open_total, weighted: weighted, by_stage: by, unknown: unknown, coverage: cov, gap: gap)
  end

  def from_csv(text, stages = DEFAULT_STAGES, quota: nil)
    forecast(CSV.parse(text, headers: true).map(&:to_h), stages, quota: quota)
  end

  def render(r, stages = DEFAULT_STAGES)
    out = +''
    stages.each_key do |s|
      next unless r.by_stage.key?(s)
      b = r.by_stage[s]
      out << format("%-12s %3d deals %12.0f open x %.0f%% = %12.0f\n", s, b[:count], b[:amount], stages[s] * 100, b[:weighted])
    end
    out << format("open pipeline %.0f, weighted forecast %.0f\n", r.open_total, r.weighted)
    out << format("pipeline coverage %.1fx, forecast gap to quota %.0f\n", r.coverage, r.gap) if r.coverage
    out << "not counted (stage not in the table): #{r.unknown.join(', ')}\n" unless r.unknown.empty?
    out
  end
end
