# frozen_string_literal: true

require "rails_helper"

RSpec.describe CreditBalancePolicy do
  subject(:policy) { described_class }

  let(:user) { create(:user) }

  permissions :show? do
    it "lets users see their own balance" do
      expect(policy).to permit(user, build(:credit_balance, user:))
    end

    it "hides another user's balance" do
      expect(policy).not_to permit(user, build(:credit_balance))
    end

    it "hides balances from signed-out visitors" do
      expect(policy).not_to permit(nil, build(:credit_balance))
    end
  end
end
