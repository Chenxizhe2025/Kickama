# frozen_string_literal: true

require 'rbconfig'

service_path = File.expand_path('market_stream.rb', __dir__)
unless system(RbConfig.ruby, '-c', service_path)
  warn 'market_stream.rb syntax check failed'
  exit 1
end

require_relative 'market_stream_backoff_test'
