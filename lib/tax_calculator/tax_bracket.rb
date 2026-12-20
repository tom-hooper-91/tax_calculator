# frozen_string_literal: true

require 'bigdecimal'

module TaxCalculator
  # A band of taxable income taxed at a single rate. Covers income above
  # lower_limit up to and including upper_limit (nil means no upper limit).
  class TaxBracket < Data.define(:lower_limit, :upper_limit, :rate)
    def income_within(taxable_income)
      top = upper_limit.nil? ? taxable_income : [taxable_income, upper_limit].min
      [top - lower_limit, 0].max
    end

    def tax_on(taxable_income)
      income_within(taxable_income) * rate / 100
    end
  end
end
