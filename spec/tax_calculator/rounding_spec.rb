# frozen_string_literal: true

RSpec.describe TaxCalculator::Rounding do
  it 'truncates to whole cents, never rounding up' do
    expect(described_class.to_cents(BigDecimal('1638.529'), 'truncate')).to eq BigDecimal('1638.52')
  end

  it 'knows which rules exist' do
    expect([described_class.rule?('truncate'), described_class.rule?('bankers')]).to eq [true, false]
  end
end
