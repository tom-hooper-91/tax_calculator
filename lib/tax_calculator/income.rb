# frozen_string_literal: true

require 'bigdecimal'

module TaxCalculator
  class InvalidIncomeError < StandardError; end

  # Turns an income as typed into taxable income: whole dollars with any cents
  # dropped, not rounded (ADR 0003).
  module Income
    # An optional "$", digits with or without correctly placed thousands
    # separators, and up to two decimal places: 100000, 100,000, $100,000.50.
    FORMAT = /\A\$?(?:\d{1,3}(?:,\d{3})+|\d+)(?:\.\d{1,2})?\z/

    def self.taxable_income(text)
      typed = text.to_s.strip
      unless typed.match?(FORMAT)
        raise InvalidIncomeError,
              "#{typed.inspect} is not a valid income. Enter an amount like 100000 or $100,000.50"
      end

      BigDecimal(typed.delete('$,')).truncate.to_i
    end
  end
end
