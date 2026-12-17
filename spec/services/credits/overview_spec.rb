# frozen_string_literal: true

require "rails_helper"

RSpec.describe Credits::Overview do
  subject(:overview) { described_class.new(balance) }

  before { freeze_time }

  context "with a Credit period that has ended" do
    let(:balance) { build(:credit_balance, period_started_at: 91.days.ago, period_ends_at: 1.day.ago) }

    it("has no days left") { expect(overview.days_until_renewal).to eq(0) }
  end

  context "with part of a day left" do
    let(:balance) { build(:credit_balance, period_started_at: 90.days.ago, period_ends_at: 1.hour.from_now) }

    it("counts it as a day") { expect(overview.days_until_renewal).to eq(1) }
  end

  context "with Added credits only, before the first signed-in request" do
    let(:balance) { build(:credit_balance, added_amount: 300) }

    it { is_expected.to have_attributes(available: 300, used_in_period: 0, days_until_renewal: nil) }
  end
end
