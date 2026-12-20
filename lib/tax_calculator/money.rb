# frozen_string_literal: true

require 'bigdecimal'

module TaxCalculator
  # Formats amounts for display.
  module Money
    # 22877.5 -> "$22,877.50"
    def self.display(amount)
      dollars, cents = BigDecimal(amount.to_s).round(2).to_s('F').split('.')
      "$#{group_thousands(dollars)}.#{cents.ljust(2, '0')}"
    end

    # 15601 -> "$15,601"
    def self.display_dollars(amount)
      "$#{group_thousands(Integer(amount).to_s)}"
    end

    def self.group_thousands(digits)
      digits.reverse.scan(/\d{1,3}/).join(',').reverse
    end
    private_class_method :group_thousands
  end
end
