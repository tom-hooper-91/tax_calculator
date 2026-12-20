# frozen_string_literal: true

require 'bigdecimal'

# The vocabulary the acceptance specifications are written in, reached through
# the step definitions. Methods speak the domain language (see GLOSSARY.md) and
# delegate to a protocol driver, so the same specifications can run against any
# channel (CLI today, web tomorrow).
module TaxEstimationDsl
  def estimate_tax(income: '50,000')
    @tax_estimate = protocol_driver.estimate_tax(income: income)
  end

  def confirm_tax_to_pay(expected)
    expect(@tax_estimate.tax_to_pay).to eq(money(expected))
  end

  def confirm_rates_used(jurisdiction:, tax_year:)
    expect([@tax_estimate.jurisdiction, @tax_estimate.tax_year]).to eq([jurisdiction, tax_year])
  end

  private

  def protocol_driver
    @protocol_driver ||= CliDriver.new
  end

  def money(amount)
    BigDecimal(amount.delete('$,'))
  end
end
