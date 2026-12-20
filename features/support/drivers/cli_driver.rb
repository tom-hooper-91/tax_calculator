# frozen_string_literal: true

require 'bigdecimal'
require 'open3'

# Protocol driver for the command line. The only acceptance layer that knows
# the tool is a CLI: it runs bin/tax_calculator as a separate process, exactly
# as a user would, and parses the printed tax estimate into domain values.
class CliDriver
  EXECUTABLE = File.expand_path('../../../bin/tax_calculator', __dir__)

  TaxEstimate = Data.define(:jurisdiction, :tax_year, :tax_to_pay)
  HEADER = %r{^Tax estimate \((?<jurisdiction>\w+), (?<tax_year>\d{4}/\d{2}) tax year rates\)$}

  def estimate_tax(income:)
    output, errors, status = Open3.capture3(EXECUTABLE, income)
    raise "tax_calculator exited #{status.exitstatus}: #{errors.strip}" unless status.success?

    header = output.match(HEADER) || {}
    TaxEstimate.new(
      jurisdiction: header[:jurisdiction],
      tax_year: header[:tax_year],
      tax_to_pay: money_on_line(output, 'Tax to pay')
    )
  end

  private

  def money_on_line(output, label)
    amount = output[/^#{Regexp.escape(label)}\s+\$([\d,]+\.\d{2})\s*$/, 1]
    raise "No '#{label}' line in output:\n#{output}" unless amount

    BigDecimal(amount.delete(','))
  end
end
