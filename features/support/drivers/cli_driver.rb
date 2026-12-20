# frozen_string_literal: true

require 'bigdecimal'
require 'open3'
require_relative '../results'

# Protocol driver for the command line. The only acceptance layer that knows
# the tool is a CLI: it runs bin/tax_calculator as a separate process, exactly
# as a user would, and parses the printed estimate into domain values. A
# non-zero exit is a refusal, carrying the message printed to standard error.
class CliDriver
  EXECUTABLE = File.expand_path('../../../bin/tax_calculator', __dir__)

  HEADER = %r{^Tax estimate \((?<jurisdiction>\w+), (?<tax_year>\d{4}/\d{2}) tax year rates\)$}
  BREAKDOWN_LINE = /^(?<tax_bracket>\$[\d,]+(?:\s–\s\$[\d,]+|\sand\sover))\s+(?<tax_rate>[\d.]+)%\s+
                    \$(?<income_in_bracket>[\d,]+\.\d{2})\s+\$(?<tax>[\d,]+\.\d{2})\s*$/x
  EFFECTIVE_RATE = /^Effective rate\s+(?<rate>[\d.]+)%\s*$/

  def estimate_tax(income:)
    output, errors, status = Open3.capture3(EXECUTABLE, income)
    return Results::Refusal.new(message: errors.strip) unless status.success?

    parse(output)
  end

  private

  def parse(output)
    header = find(output, HEADER, 'estimate header')
    Results::Estimate.new(
      jurisdiction: header[:jurisdiction],
      tax_year: header[:tax_year],
      taxable_income: money_on_line(output, 'Taxable income'),
      tax_breakdown: tax_breakdown(output),
      effective_rate: BigDecimal(find(output, EFFECTIVE_RATE, 'effective rate line')[:rate]),
      tax_to_pay: money_on_line(output, 'Tax to pay')
    )
  end

  # Brackets the income doesn't reach have no line, so there may be none.
  def tax_breakdown(output)
    output.each_line.filter_map do |text|
      line = text.match(BREAKDOWN_LINE) or next
      Results::BreakdownLine.new(
        tax_bracket: line[:tax_bracket],
        tax_rate: BigDecimal(line[:tax_rate]),
        income_in_bracket: money(line[:income_in_bracket]),
        tax: money(line[:tax])
      )
    end
  end

  def money_on_line(output, label)
    money(find(output, /^#{Regexp.escape(label)}\s+\$(?<amount>[\d,]+\.\d{2})\s*$/, "'#{label}' line")[:amount])
  end

  def find(output, pattern, description)
    output.match(pattern) or raise "No #{description} in output:\n#{output}"
  end

  def money(amount)
    BigDecimal(amount.delete(','))
  end
end
