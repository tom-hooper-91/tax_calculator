# frozen_string_literal: true

require 'bigdecimal'

module TaxCalculator
  # Formats amounts for display, e.g. 22877.5 -> "$22,877.50".
  module Money
    def self.display(amount)
      dollars, cents = BigDecimal(amount.to_s).round(2).to_s('F').split('.')
      "$#{dollars.reverse.scan(/\d{1,3}/).join(',').reverse}.#{cents.ljust(2, '0')}"
    end
  end
end
