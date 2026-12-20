# frozen_string_literal: true

RSpec.describe TaxCalculator::Income do
  describe '.taxable_income' do
    {
      '100000' => 100_000,
      '100,000' => 100_000,
      '$100,000' => 100_000,
      '100000.5' => 100_000,
      '100000.50' => 100_000,
      '$100,000.99' => 100_000, # dropped, not rounded up to 100,001
      '1,234,567' => 1_234_567,
      ' 100000 ' => 100_000,
      '0' => 0,
      '0.99' => 0
    }.each do |text, expected|
      it "accepts #{text.inspect} as $#{expected}" do
        expect(described_class.taxable_income(text)).to eq expected
      end
    end

    [
      '', '   ', '100k', '1e5', '-5000', '$-5,000', '100000.123', '1,00,000', '100,00', ',100',
      '100,000.', '.50', '$', '100 000', 'one hundred'
    ].each do |text|
      it "rejects #{text.inspect}" do
        expect { described_class.taxable_income(text) }
          .to raise_error(TaxCalculator::InvalidIncomeError, /is not a valid income/)
      end
    end

    it 'names the income as typed and shows how to enter one' do
      expect { described_class.taxable_income('100k') }.to raise_error(
        TaxCalculator::InvalidIncomeError,
        '"100k" is not a valid income. Enter an amount like 100000 or $100,000.50'
      )
    end
  end
end
