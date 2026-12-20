# frozen_string_literal: true

RSpec.describe TaxCalculator::Money do
  {
    '0' => '$0.00',
    '5.5' => '$5.50',
    '999.99' => '$999.99',
    '1050' => '$1,050.00',
    '22877.5' => '$22,877.50',
    '1234567.89' => '$1,234,567.89'
  }.each do |amount, expected|
    it "displays #{amount} as #{expected}" do
      expect(described_class.display(BigDecimal(amount))).to eq expected
    end
  end
end
