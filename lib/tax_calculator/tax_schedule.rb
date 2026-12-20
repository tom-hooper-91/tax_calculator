# frozen_string_literal: true

module TaxCalculator
  # The tax brackets and rounding rule one jurisdiction applies in one tax year.
  TaxSchedule = Data.define(:jurisdiction, :tax_year, :brackets, :rounding) do
    # Tax on a whole-dollar taxable income. Each bracket's tax is kept exact
    # and the total is rounded once, using the jurisdiction's rule (ADR 0003).
    def tax_to_pay(taxable_income)
      exact = brackets.sum(BigDecimal('0')) { |bracket| bracket.tax_on(taxable_income) }
      round_to_cents(exact)
    end

    private

    def round_to_cents(amount)
      case rounding
      when 'truncate' then amount.truncate(2)
      else raise ArgumentError, "Unknown rounding rule: #{rounding}"
      end
    end
  end
end
