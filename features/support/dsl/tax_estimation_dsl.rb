# frozen_string_literal: true

require 'bigdecimal'
require_relative '../results'

# The vocabulary the acceptance specifications are written in, reached through
# the step definitions. Methods speak the domain language (see GLOSSARY.md) and
# delegate to a protocol driver, so the same specifications can run against any
# channel (CLI today, web tomorrow).
module TaxEstimationDsl
  def estimate_tax(income: '50,000')
    @income = income
    @result = protocol_driver.estimate_tax(income: income)
  end

  def confirm_tax_to_pay(expected)
    expect(plain(tax_estimate.tax_to_pay)).to eq(plain(money(expected)))
  end

  def confirm_taxable_income(expected)
    expect(plain(tax_estimate.taxable_income)).to eq(plain(money(expected)))
  end

  def confirm_rates_used(jurisdiction:, tax_year:)
    expect([tax_estimate.jurisdiction, tax_estimate.tax_year]).to eq([jurisdiction, tax_year])
  end

  # Expected rows use the column headings of the breakdown table in the
  # specification: tax bracket, tax rate, income in bracket, tax.
  def confirm_tax_breakdown(expected_rows)
    expected = expected_rows.map do |row|
      {
        tax_bracket: row.fetch('tax bracket'),
        tax_rate: percentage(row.fetch('tax rate')),
        income_in_bracket: money(row.fetch('income in bracket')),
        tax: money(row.fetch('tax'))
      }
    end
    expect(plain(tax_estimate.tax_breakdown)).to eq(plain(expected))
  end

  def confirm_effective_rate(expected)
    expect(plain(tax_estimate.effective_rate)).to eq(plain(percentage(expected)))
  end

  # A refusal must name the income as typed and say it is not valid.
  def confirm_refused_as_invalid_income
    expect(@result).to be_a(Results::Refusal), "Expected a refusal, got a tax estimate for #{@income}"
    expect(@result.message).to include(@income, 'not a valid income')
  end

  private

  # The tax estimate, failing clearly if the system refused to give one.
  def tax_estimate
    raise "Expected a tax estimate for #{@income}, but it was refused: #{@result.message}" if refused?

    @result
  end

  def refused?
    @result.is_a?(Results::Refusal)
  end

  # Shows BigDecimals as plain numbers ("15600.0", not "0.156e5") so that
  # failures read clearly. Equal amounts always give equal plain forms.
  def plain(value)
    case value
    when BigDecimal then value.to_s('F')
    when Array then value.map { |item| plain(item) }
    when Hash then value.transform_values { |item| plain(item) }
    else value
    end
  end

  def percentage(rate)
    BigDecimal(rate.delete('%'))
  end

  def protocol_driver
    @protocol_driver ||= CliDriver.new
  end

  def money(amount)
    BigDecimal(amount.delete('$,'))
  end
end
