# frozen_string_literal: true

module MarketStreamBackoff
  module_function

  def delay_for(attempt, base: 1, max: 120, jitter: 0.0, rng: Random::DEFAULT)
    raise ArgumentError, 'attempt must be non-negative' if attempt.negative?
    raise ArgumentError, 'base must be positive' unless base.positive?
    raise ArgumentError, 'max must be positive' unless max.positive?
    raise ArgumentError, 'jitter must be between 0.0 and 1.0' unless jitter.between?(0.0, 1.0)

    capped_delay = [base.to_f * (2**attempt), max.to_f].min
    return normalized(capped_delay) if jitter.zero?

    spread = capped_delay * jitter
    jittered_delay = capped_delay + (((rng.rand * 2.0) - 1.0) * spread)
    normalized([[jittered_delay, 0.0].max, max.to_f].min)
  end

  def normalized(value)
    value == value.to_i ? value.to_i : value
  end
end
