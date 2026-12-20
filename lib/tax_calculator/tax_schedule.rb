# frozen_string_literal: true

module TaxCalculator
  # The tax brackets and rounding rule one jurisdiction applies in one tax year.
  class TaxSchedule < Data.define(:jurisdiction, :tax_year, :brackets, :rounding)
    # How each rounding rule takes an exact amount to whole cents. The single
    # source of truth: config is checked against these names.
    ROUNDING_RULES = {
      'truncate' => ->(amount) { amount.truncate(2) } # ADR 0003
    }.freeze

    # Estimate for a whole-dollar taxable income. Each bracket's tax is kept
    # exact and the total is rounded once, by the jurisdiction's rule. Breakdown
    # lines are rounded by the same rule.
    def estimate(taxable_income)
      TaxEstimate.new(
        jurisdiction:, tax_year:, taxable_income:,
        tax_breakdown: tax_breakdown(taxable_income),
        tax_to_pay: tax_to_pay(taxable_income)
      )
    end

    def tax_to_pay(taxable_income)
      exact = brackets.sum(BigDecimal('0')) { |bracket| bracket.tax_on(taxable_income) }
      round_to_cents(exact)
    end

    private

    def tax_breakdown(taxable_income)
      brackets.filter_map do |bracket|
        income_in_bracket = bracket.income_within(taxable_income)
        next unless income_in_bracket.positive?

        BracketTax.new(tax_bracket: bracket, income_in_bracket:, tax: round_to_cents(bracket.tax_on(taxable_income)))
      end
    end

    def round_to_cents(amount)
      ROUNDING_RULES.fetch(rounding).call(amount)
    end
  end
end
