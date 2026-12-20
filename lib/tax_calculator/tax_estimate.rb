# frozen_string_literal: true

require 'bigdecimal'

module TaxCalculator
  # The answer for one income: the tax to pay, its tax breakdown, and the
  # effective rate (see GLOSSARY.md).
  TaxEstimate = Data.define(:jurisdiction, :tax_year, :taxable_income, :tax_breakdown, :tax_to_pay) do
    # Tax to pay as a percentage of the whole income, rounded for display only.
    def effective_rate
      return BigDecimal('0') if taxable_income.zero?

      (tax_to_pay * 100 / taxable_income).round(2, :half_up)
    end
  end

  # One line of a tax breakdown: a tax bracket the income reaches, the income
  # falling in it, and the tax on that portion.
  BracketTax = Data.define(:tax_bracket, :income_in_bracket, :tax)
end
