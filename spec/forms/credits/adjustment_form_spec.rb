# frozen_string_literal: true

require "rails_helper"

RSpec.describe Credits::AdjustmentForm, :backend do
  let(:user) { create(:user) }
  let(:coordinator) { create(:user, roles: [:coordinator]) }
  let(:configuration) { Credits::Configuration.new("CREDITS_ENABLED" => "true") }

  before { allow(Mp::Application.config).to receive(:credits).and_return(configuration) }

  it "makes the Credit adjustment" do
    form = described_class.new(user:, coordinator:, amount: "25", reason: "Project grant")

    form.save

    expect(user.reload.credit_balance.added_amount).to eq(25)
  end

  it "accepts a deduction" do
    create(:credit_balance, user:, added_amount: 30)

    expect(described_class.new(user:, coordinator:, amount: "-30", reason: "Correction").save).to be(true)
  end

  {
    "" => "can't be blank",
    "0" => "must be other than 0",
    "1.5" => "must be an integer",
    "ten" => "is not a number",
    "1000001" => "must be in -1000000..1000000"
  }.each do |amount, message|
    it "refuses #{amount.inspect} as the amount" do
      form = described_class.new(user:, coordinator:, amount:, reason: "Project grant")

      expect([form.save, form.errors.messages]).to eq([false,  amount: [message]])
    end
  end

  it "refuses a blank reason" do
    form = described_class.new(user:, coordinator:, amount: "25", reason: "  ")

    expect([form.save, form.errors.messages]).to eq([false, reason: ["can't be blank"]])
  end

  it "changes nothing when invalid" do
    expect { described_class.new(user:, coordinator:, amount: "0", reason: "").save }
      .not_to change(CreditTransaction, :count)
  end

  it "refuses a deduction larger than the balance" do
    create(:credit_balance, user:, added_amount: 30)
    form = described_class.new(user:, coordinator:, amount: "-31", reason: "Correction")

    expect([form.save, form.errors.messages]).to eq([false, amount: ["can't deduct more than the balance"]])
  end
end
