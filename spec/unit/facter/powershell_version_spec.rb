require 'spec_helper'
require 'facter'
require 'facter/powershell_version'

describe :powershell_version, type: :fact do
  subject(:fact) { Facter.fact(:powershell_version) }

  before :each do
    Facter.clear
    allow(Facter.fact(:kernel)).to receive(:value).and_return('windows')
    allow(Facter).to receive(:warn)
  end

  it 'returns the version from the powershell output' do
    allow(Facter::Core::Execution).to receive(:execute).and_return("5.1.19041.4170\r\n")
    expect(fact.value).to eq('5.1.19041')
  end

  it 'returns the placeholder version when the output has no version' do
    allow(Facter::Core::Execution).to receive(:execute).and_return('unexpected output')
    expect(fact.value).to eq('0.0.0')
  end

  it 'returns the placeholder version when the execution fails' do
    allow(Facter::Core::Execution).to receive(:execute).and_raise(Facter::Core::Execution::ExecutionFailure)
    expect(fact.value).to eq('0.0.0')
  end
end
