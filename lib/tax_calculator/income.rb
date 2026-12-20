# frozen_string_literal: true

require 'bigdecimal'

module TaxCalculator
  # Turns an income as typed ("$100,000.99") into taxable income: whole
  # dollars with any cents dropped, not rounded (ADR 0003).
  module Income
    def self.taxable_income(text)
      BigDecimal(text.delete('$,')).truncate.to_i
    end
  end
end
