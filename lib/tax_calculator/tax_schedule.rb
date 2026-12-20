# frozen_string_literal: true

module TaxCalculator
  # The tax brackets and rounding rule one jurisdiction applies in one tax year.
  TaxSchedule = Data.define(:jurisdiction, :tax_year, :brackets, :rounding) do
    # Estimate for a whole-dollar taxable income. Each bracket's tax is kept
    # exact and the total is rounded once, using the jurisdiction's rule
    # (ADR 0003). Breakdown lines are rounded the same way, for display.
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
      brackets.select { |bracket| bracket.income_within(taxable_income).positive? }.map do |bracket|
        BracketTax.new(
          tax_bracket: bracket,
          income_in_bracket: bracket.income_within(taxable_income),
          tax: round_to_cents(bracket.tax_on(taxable_income))
        )
      end
    end

    def round_to_cents(amount)
      case rounding
      when 'truncate' then amount.truncate(2)
      else raise ArgumentError, "Unknown rounding rule: #{rounding}"
      end
    end
  end
end
