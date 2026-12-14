# frozen_string_literal: true

require "rails_helper"

RSpec.describe Credits::Charge do
  subject(:charge) { described_class.call(project_item, shown_price:, configuration:) }

  let(:user) { create(:user) }
  let(:configuration) { Credits::Configuration.new("CREDITS_ENABLED" => "true") }
  let(:offer) { create(:offer, credit_price: 300) }
  let(:project_item) { create(:project_item, offer:, project: create(:project, user:)) }
  # As the order summary sends it back.
  let(:shown_price) { "300" }

  context "with enough Automatic credits" do
    before do
      create(:credit_balance, user:, automatic_amount: 400, added_amount: 100)
      charge
    end

    it "takes only Automatic credits" do
      expect(user.reload.credit_balance).to have_attributes(automatic_amount: 100, added_amount: 100)
    end

    it "records the charge for the Order" do
      expect(user.credit_transactions.sole).to have_attributes(
        kind: "charge", automatic_change: -300, added_change: 0, balance_after: 200, project_item:
      )
    end
  end

  context "with too few Automatic credits" do
    before do
      create(:credit_balance, user:, automatic_amount: 200, added_amount: 150)
      charge
    end

    it "takes the Automatic credits first, then Added credits" do
      expect(user.reload.credit_balance).to have_attributes(automatic_amount: 0, added_amount: 50)
    end

    it "records the change to each kind of Credits" do
      expect(user.credit_transactions.sole).to have_attributes(automatic_change: -200, added_change: -100,
                                                               balance_after: 50)
    end
  end

  context "with a balance smaller than the price" do
    before { create(:credit_balance, user:, automatic_amount: 200, added_amount: 99) }

    it "refuses the charge with the price and the balance" do
      expect { charge }.to raise_error(
        an_instance_of(Credits::Charge::InsufficientCredits).and(having_attributes(price: 300, balance: 299))
      )
    end

    it "leaves the balance unchanged" do
      expect { suppress(Credits::Charge::InsufficientCredits) { charge } }
        .not_to(change { user.reload.credit_balance.attributes.values_at("automatic_amount", "added_amount") })
    end
  end

  context "with a balance whose Credit period has ended" do
    before do
      create(:credit_balance, user:, automatic_amount: 0, added_amount: 0,
                              period_started_at: 100.days.ago, period_ends_at: 10.days.ago)
      charge
    end

    it "renews the Automatic credits before charging" do
      expect(user.reload.credit_balance).to have_attributes(automatic_amount: 700, added_amount: 0)
    end
  end

  context "with a price other than the one the summary showed" do
    let(:shown_price) { "250" }

    before { create(:credit_balance, user:, automatic_amount: 400) }

    it "refuses the charge with the current price" do
      expect { charge }.to raise_error(
        an_instance_of(Credits::Charge::PriceChanged).and(having_attributes(price: 300))
      )
    end

    it "leaves the balance unchanged" do
      expect { suppress(Credits::Charge::PriceChanged) { charge } }
        .not_to(change { user.reload.credit_balance.automatic_amount })
    end
  end

  context "with a price the summary didn't show" do
    let(:shown_price) { "" }

    before { create(:credit_balance, user:, automatic_amount: 400) }

    it "refuses the charge" do
      expect { charge }.to raise_error(Credits::Charge::PriceChanged)
    end
  end

  shared_examples "free of charge" do
    let(:shown_price) { "" }

    before { create(:credit_balance, user:, automatic_amount: 400) }

    it "takes no Credits" do
      charge
      expect(user.credit_transactions).to be_empty
    end
  end

  context "with an offer without a price" do
    let(:offer) { create(:offer) }

    it_behaves_like "free of charge"
  end

  context "with an offer not ordered through the Marketplace that holds a price" do
    let(:offer) { build(:offer, internal: false, credit_price: 300).tap { |o| o.save(validate: false) } }

    it_behaves_like "free of charge"
  end

  context "with a Deployable Service offer that holds a price" do
    let(:offer) do
      build(:offer, deployable_service: create(:deployable_service), credit_price: 300)
        .tap { |o| o.save(validate: false) }
    end

    it_behaves_like "free of charge"
  end

  context "when Credits are off" do
    let(:configuration) { Credits::Configuration.new("CREDITS_ENABLED" => "false") }

    it_behaves_like "free of charge"
  end

  context "with a bundle" do
    let(:project_item) do
      create(:project_item, offer:, bundle: create(:bundle, main_offer: offer), project: create(:project, user:))
    end

    it_behaves_like "free of charge"
  end
end
