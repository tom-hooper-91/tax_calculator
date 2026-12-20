# frozen_string_literal: true

require 'stringio'

RSpec.describe TaxCalculator::Cli do
  let(:out) { StringIO.new }
  let(:err) { StringIO.new }

  def run(*argv)
    described_class.new(out: out, err: err).run(argv)
  end

  describe 'with a valid income' do
    before { run('100000') }

    it 'opens with the jurisdiction and tax year whose rates were used' do
      expect(out.string.lines.first).to eq "Tax estimate (NZ, 2025/26 tax year rates)\n"
    end

    it 'prints the taxable income' do
      expect(out.string).to include 'Taxable income   $100,000.00'
    end

    it 'prints the effective rate' do
      expect(out.string).to include 'Effective rate   22.88%'
    end

    it 'prints the tax to pay' do
      expect(out.string).to include 'Tax to pay       $22,877.50'
    end
  end

  it 'exits 0 for a valid income' do
    expect(run('100000')).to eq 0
  end

  describe 'with an invalid income' do
    it 'exits 1' do
      expect(run('100k')).to eq 1
    end

    it 'explains the problem on standard error and prints no estimate' do
      run('100k')

      expect([err.string, out.string])
        .to eq ["Error: \"100k\" is not a valid income. Enter an amount like 100000 or $100,000.50\n", '']
    end
  end

  [[], %w[100 000]].each do |argv|
    it "shows usage and exits 1 when given #{argv.size} arguments" do
      exit_code = run(*argv)

      expect([exit_code, err.string]).to match [1, start_with('Usage: bin/tax_calculator <income>')]
    end
  end
end
