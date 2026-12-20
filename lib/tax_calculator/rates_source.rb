# frozen_string_literal: true

require 'bigdecimal'
require 'yaml'

module TaxCalculator
  class InvalidRatesError < StandardError; end

  # Loads tax schedules from config/tax_rates.yml (ADR 0004) and checks them,
  # so a typo in the rates fails loudly instead of producing wrong tax.
  class RatesSource
    DEFAULT_PATH = File.expand_path('../../config/tax_rates.yml', __dir__)
    ROUNDING_RULES = %w[truncate].freeze

    def self.load(path = DEFAULT_PATH)
      new(YAML.safe_load_file(path))
    end

    def initialize(config)
      @config = config
    end

    def schedule(jurisdiction:, tax_year: nil)
      settings = @config.fetch(jurisdiction) { raise InvalidRatesError, "No rates for jurisdiction #{jurisdiction}" }
      tax_year ||= settings.fetch('tax_years').keys.max
      rows = settings.fetch('tax_years').fetch(tax_year) do
        raise InvalidRatesError, "No #{jurisdiction} rates for tax year #{tax_year}"
      end

      TaxSchedule.new(jurisdiction:, tax_year:, brackets: build_brackets(rows), rounding: rounding(settings))
    end

    private

    def rounding(settings)
      rule = settings['rounding']
      raise InvalidRatesError, "Unknown rounding rule: #{rule.inspect}" unless ROUNDING_RULES.include?(rule)

      rule
    end

    def build_brackets(rows)
      raise InvalidRatesError, 'A tax year needs at least one bracket' if rows.nil? || rows.empty?

      lower_limit = 0
      rows.each_with_index.map do |row, index|
        bracket = build_bracket(row, lower_limit, last: index == rows.size - 1)
        lower_limit = bracket.upper_limit
        bracket
      end
    end

    def build_bracket(row, lower_limit, last:)
      upper_limit = row['upper_limit']
      rate = BigDecimal(row.fetch('rate').to_s)
      validate_upper_limit(upper_limit, lower_limit, last:)
      raise InvalidRatesError, "Rate must be between 0 and 100, got #{rate.to_s('F')}" unless rate.between?(0, 100)

      TaxBracket.new(lower_limit:, upper_limit:, rate:)
    end

    def validate_upper_limit(upper_limit, lower_limit, last:)
      if upper_limit.nil?
        raise InvalidRatesError, 'Only the last bracket may have no upper limit' unless last
      elsif last
        raise InvalidRatesError, 'The last bracket must have no upper limit'
      elsif upper_limit <= lower_limit
        raise InvalidRatesError, "Bracket upper limits must ascend (#{upper_limit} after #{lower_limit})"
      end
    end
  end
end
