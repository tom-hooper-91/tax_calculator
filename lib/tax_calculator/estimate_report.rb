# frozen_string_literal: true

module TaxCalculator
  # Renders a tax estimate as the plain-text report the CLI prints.
  class EstimateReport
    ROW = '%-20s %6s %19s %12s'

    def initialize(estimate)
      @estimate = estimate
    end

    # Sections separated by blank lines: rates used, taxable income, the tax
    # breakdown, then the totals.
    def to_s
      [heading, taxable_income, breakdown, totals].map { |section| section.join("\n") }.join("\n\n")
    end

    private

    def heading
      ["Tax estimate (#{@estimate.jurisdiction.upcase}, #{@estimate.tax_year} tax year rates)"]
    end

    def taxable_income
      ["Taxable income   #{Money.display(@estimate.taxable_income)}"]
    end

    def breakdown
      header = format(ROW, 'Bracket', 'Rate', 'Income in bracket', 'Tax')
      [header, *@estimate.tax_breakdown.map { |line| breakdown_row(line) }]
    end

    def totals
      [
        "Tax to pay       #{Money.display(@estimate.tax_to_pay)}",
        "Effective rate   #{percentage(@estimate.effective_rate)}"
      ]
    end

    def breakdown_row(line)
      format(ROW, bracket_label(line.tax_bracket), "#{line.tax_bracket.rate.to_s('F')}%",
             Money.display(line.income_in_bracket), Money.display(line.tax))
    end

    # Rounded half up to two decimal places, for display: 29.4897… -> "29.49%".
    def percentage(rate)
      whole, fraction = rate.round(2, :half_up).to_s('F').split('.')
      "#{whole}.#{fraction.ljust(2, '0')}%"
    end

    # IRD's wording: "$0 – $15,600", "$15,601 – $53,500", "$180,001 and over".
    def bracket_label(bracket)
      from = bracket.lower_limit.zero? ? 0 : bracket.lower_limit + 1
      return "#{Money.display_dollars(from)} and over" if bracket.upper_limit.nil?

      "#{Money.display_dollars(from)} – #{Money.display_dollars(bracket.upper_limit)}"
    end
  end
end
