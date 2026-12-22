# frozen_string_literal: true

require "rails_helper"

RSpec.describe CreditTransactionPolicy do
  let(:own) { create(:credit_transaction) }
  let(:others) { create(:credit_transaction) }

  before { others }

  it "scopes the history to the user's own transactions" do
    expect(described_class::Scope.new(own.user, CreditTransaction).resolve).to contain_exactly(own)
  end

  it "shows signed-out visitors nothing" do
    expect(described_class::Scope.new(nil, CreditTransaction).resolve).to be_empty
  end
end
