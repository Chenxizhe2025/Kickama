# frozen_string_literal: true

require 'minitest/autorun'
require_relative 'market_stream_backoff'

class MarketStreamBackoffTest < Minitest::Test
  class FixedRandom
    def initialize(*values)
      @values = values
    end

    def rand
      @values.shift || 0.5
    end
  end

  def test_initial_delay_uses_base_delay
    assert_equal 1, MarketStreamBackoff.delay_for(0, base: 1, max: 120)
  end

  def test_delay_grows_exponentially
    assert_equal 2, MarketStreamBackoff.delay_for(1, base: 1, max: 120)
    assert_equal 64, MarketStreamBackoff.delay_for(6, base: 1, max: 120)
  end

  def test_delay_is_capped_at_maximum
    assert_equal 120, MarketStreamBackoff.delay_for(7, base: 1, max: 120)
    assert_equal 120, MarketStreamBackoff.delay_for(20, base: 1, max: 120)
  end

  def test_jitter_respects_lower_and_upper_bounds_before_cap
    assert_in_delta 8.0, MarketStreamBackoff.delay_for(0, base: 10, max: 100, jitter: 0.2, rng: FixedRandom.new(0.0)), 0.0001
    assert_in_delta 12.0, MarketStreamBackoff.delay_for(0, base: 10, max: 100, jitter: 0.2, rng: FixedRandom.new(1.0)), 0.0001
  end

  def test_jitter_never_exceeds_maximum_cap
    assert_equal 50, MarketStreamBackoff.delay_for(4, base: 10, max: 50, jitter: 0.5, rng: FixedRandom.new(1.0))
  end

  def test_invalid_parameters_are_rejected
    assert_raises(ArgumentError) { MarketStreamBackoff.delay_for(-1) }
    assert_raises(ArgumentError) { MarketStreamBackoff.delay_for(0, base: 0) }
    assert_raises(ArgumentError) { MarketStreamBackoff.delay_for(0, max: 0) }
    assert_raises(ArgumentError) { MarketStreamBackoff.delay_for(0, jitter: 1.1) }
  end
end
