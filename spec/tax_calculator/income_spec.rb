# frozen_string_literal: true

RSpec.describe TaxCalculator::Income do
  describe '.taxable_income' do
    {
      '100000' => 100_000,
      '100,000' => 100_000,
      '$100,000' => 100_000,
      '100000.50' => 100_000,
      '$100,000.99' => 100_000, # dropped, not rounded up to 100,001
      '0' => 0,
      '0.99' => 0
    }.each do |text, expected|
      it "is $#{expected} for #{text.inspect}" do
        expect(described_class.taxable_income(text)).to eq expected
      end
    end
  end
end
