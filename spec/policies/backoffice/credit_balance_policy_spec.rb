# frozen_string_literal: true

require "rails_helper"

RSpec.describe Backoffice::CreditBalancePolicy, :backend do
  subject(:policy) { described_class }

  let(:record) { build(:credit_balance) }

  # Finding users, seeing their Credits and changing them.
  permissions :index?, :show?, :update? do
    it "permits coordinators" do
      expect(policy).to permit(build(:user, roles: [:coordinator]), record)
    end

    it "refuses admins" do
      expect(policy).not_to permit(build(:user, roles: [:admin]), record)
    end

    it "refuses executives" do
      expect(policy).not_to permit(build(:user, roles: [:executive]), record)
    end

    it "refuses provider data administrators" do
      user = create(:user)
      create(:provider, data_administrators: [build(:data_administrator, email: user.email)])

      expect(policy).not_to permit(user.reload, record)
    end

    it "refuses other users" do
      expect(policy).not_to permit(build(:user), record)
    end

    it "refuses signed-out visitors" do
      expect(policy).not_to permit(nil, record)
    end
  end
end
