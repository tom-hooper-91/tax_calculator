# frozen_string_literal: true

module TaxCalculator
  # How a jurisdiction takes an exact amount of tax to whole cents. The single
  # source of truth for rounding rules: config is checked against these names.
  module Rounding
    RULES = {
      'truncate' => ->(amount) { amount.truncate(2) } # ADR 0003
    }.freeze

    def self.rule?(name)
      RULES.key?(name)
    end

    def self.to_cents(amount, rule)
      RULES.fetch(rule).call(amount)
    end
  end
end
