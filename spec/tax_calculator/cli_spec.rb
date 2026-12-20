# frozen_string_literal: true

require 'stringio'

RSpec.describe TaxCalculator::Cli do
  subject(:output) do
    out = StringIO.new
    described_class.new(out: out).run([income])
    out.string
  end

  let(:income) { '100000' }

  it 'opens with the jurisdiction and tax year whose rates were used' do
    expect(output.lines.first).to eq "Tax estimate (NZ, 2025/26 tax year rates)\n"
  end

  it 'prints the taxable income' do
    expect(output).to include 'Taxable income   $100,000.00'
  end

  it 'prints the effective rate' do
    expect(output).to include 'Effective rate   22.88%'
  end

  it 'prints the tax to pay' do
    expect(output).to include 'Tax to pay       $22,877.50'
  end
end
