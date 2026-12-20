# frozen_string_literal: true

require 'bigdecimal'
require 'open3'

# Protocol driver for the command line. The only acceptance layer that knows
# the tool is a CLI: it runs bin/tax_calculator as a separate process, exactly
# as a user would, and parses the printed tax estimate into domain values.
class CliDriver
  EXECUTABLE = File.expand_path('../../../bin/tax_calculator', __dir__)

  TaxEstimate = Data.define(:jurisdiction, :tax_year, :taxable_income, :tax_breakdown, :effective_rate, :tax_to_pay)
  HEADER = %r{^Tax estimate \((?<jurisdiction>\w+), (?<tax_year>\d{4}/\d{2}) tax year rates\)$}
  BREAKDOWN_ROW = /^(?<tax_bracket>\$[\d,]+(?:\s–\s\$[\d,]+|\sand\sover))\s+(?<tax_rate>[\d.]+)%\s+
                   \$(?<income_in_bracket>[\d,]+\.\d{2})\s+\$(?<tax>[\d,]+\.\d{2})\s*$/x
  EFFECTIVE_RATE = /^Effective rate\s+(?<rate>[\d.]+)%\s*$/

  def estimate_tax(income:)
    output, errors, status = Open3.capture3(EXECUTABLE, income)
    raise "tax_calculator exited #{status.exitstatus}: #{errors.strip}" unless status.success?

    parse(output)
  end

  private

  def parse(output)
    header = output.match(HEADER) || {}
    TaxEstimate.new(
      jurisdiction: header[:jurisdiction],
      tax_year: header[:tax_year],
      taxable_income: money_on_line(output, 'Taxable income', required: false),
      tax_breakdown: tax_breakdown(output),
      effective_rate: effective_rate(output),
      tax_to_pay: money_on_line(output, 'Tax to pay')
    )
  end

  def tax_breakdown(output)
    output.each_line.filter_map do |line|
      row = line.match(BREAKDOWN_ROW) or next
      {
        tax_bracket: row[:tax_bracket],
        tax_rate: BigDecimal(row[:tax_rate]),
        income_in_bracket: BigDecimal(row[:income_in_bracket].delete(',')),
        tax: BigDecimal(row[:tax].delete(','))
      }
    end
  end

  def effective_rate(output)
    rate = output[EFFECTIVE_RATE, :rate]
    rate && BigDecimal(rate)
  end

  def money_on_line(output, label, required: true)
    amount = output[/^#{Regexp.escape(label)}\s+\$([\d,]+\.\d{2})\s*$/, 1]
    return if amount.nil? && !required
    raise "No '#{label}' line in output:\n#{output}" unless amount

    BigDecimal(amount.delete(','))
  end
end
