# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Ordering an offer with a Credit price" do
  subject(:place_order) do
    post service_summary_path(offer.service),
         params: { customizable_project_item: { project_id: project.id }, credit_price: shown_price }
  end

  let(:user) { create(:user) }
  let!(:project) { create(:project, user:) }
  let(:offer) { create(:offer, credit_price: 50, offer_category: create(:service_category, name: "Compute")) }
  let(:shown_price) { "50" }
  let(:page) { response.parsed_body }

  before do
    allow(Mp::Application.config).to receive(:credits)
      .and_return(Credits::Configuration.new("CREDITS_ENABLED" => "true"))
    allow(Checkin::CheckVoMembership).to receive(:call).and_return(
      Checkin::CheckVoMembership::CheckResult.new(status: :member)
    )
    create(:credit_balance, user:, automatic_amount: 30, added_amount: 40,
                            period_started_at: 1.day.ago, period_ends_at: 89.days.from_now)
    sign_in(user)
    put service_choose_offer_path(offer.service), params: { customizable_project_item: { offer_id: offer.iid } }
  end

  context "with the order summary" do
    before { get service_summary_path(offer.service) }

    it "shows the price and the balance" do
      expect(page.css("[data-e2e='order-credits']").css("dt, dd").map { |el| el.text.squish })
        .to eq(["Price", "50 Credits", "Your Credit balance", "70 Credits"])
    end

    it "sends the price back with the Order" do
      expect(page.at_css("#order-form input[name='credit_price']")["value"]).to eq("50")
    end
  end

  context "with enough Credits" do
    it "places the Order" do
      expect { place_order }.to change(project.project_items, :count).by(1)
    end

    it "takes the price, Automatic credits first" do
      place_order
      expect(user.reload.credit_balance).to have_attributes(automatic_amount: 0, added_amount: 20)
    end
  end

  context "with My credits after the Order" do
    before do
      place_order
      get credits_path
    end

    it "shows the charge with its resource, the Offer's category and the balance" do
      expect(page.css("[data-e2e='credits-history'] tbody tr").first.css("td").map { |cell| cell.text.squish })
        .to eq(["#{offer.service.name} #{offer.name}", "Compute", Time.zone.today.strftime("%d-%m-%Y"), "-50", "20"])
    end

    it "counts the charge in the Credits used in this period" do
      expect(page.css("[data-e2e='credits-card']").map { |card| card.text.squish })
        .to include("Credits used in this period 50")
    end
  end

  context "with the price changed after the Order" do
    before do
      place_order
      offer.update!(credit_price: 10)
      get credits_path
    end

    it "keeps the price that was charged" do
      expect(page.css("[data-e2e='credits-history'] tbody tr").first.css("td")[3].text.squish).to eq("-50")
    end
  end

  context "with too few Credits" do
    let(:offer) { create(:offer, credit_price: 71) }
    let(:shown_price) { "71" }

    it "places no Order" do
      expect { place_order }.not_to change(ProjectItem, :count)
    end

    it "sends nothing to JIRA and no email" do
      expect { place_order }.not_to have_enqueued_job
    end

    it "tells the user the price and their balance" do
      place_order
      expect(page.css(".alert").text.squish)
        .to include("This Order costs 71 Credits, but your balance is 70 Credits.")
    end

    it "takes no Credits" do
      place_order
      expect(user.reload.credit_balance).to have_attributes(automatic_amount: 30, added_amount: 40)
    end
  end

  context "with a price changed after the summary was shown" do
    let(:shown_price) { "40" }

    it "places no Order" do
      expect { place_order }.not_to change(ProjectItem, :count)
    end

    it "takes no Credits" do
      place_order
      expect(user.reload.credit_balance).to have_attributes(automatic_amount: 30, added_amount: 40)
    end

    it "shows the summary again with the new price" do
      place_order
      expect(page.css("[data-e2e='order-credits'] dd").first.text.squish).to eq("50 Credits")
    end

    it "sends the new price back with the confirmed Order" do
      place_order
      expect(page.at_css("#order-form input[name='credit_price']")["value"]).to eq("50")
    end

    it "asks the user to confirm the new price" do
      place_order
      expect(page.css(".alert").text.squish).to include("The price of this Order has changed to 50 Credits.")
    end
  end

  context "with a price cleared after the summary was shown" do
    before { offer.update!(credit_price: nil) }

    it "asks the user to confirm the Order without Credits" do
      place_order
      expect(page.css(".alert").text.squish).to include("This Order no longer costs Credits.")
    end
  end

  # The price comes from the Offer, whatever the summary sends back.
  context "with a lower price sent back than the Offer has" do
    let(:offer) { create(:offer, credit_price: 70) }
    let(:shown_price) { "1" }

    it "places no Order" do
      expect { place_order }.not_to change(ProjectItem, :count)
    end
  end

  shared_examples "free of charge" do
    it "shows no price on the summary" do
      get service_summary_path(offer.service)
      expect(page.css("[data-e2e='order-credits']")).to be_empty
    end

    it "places the Order" do
      expect { place_order }.to change(project.project_items, :count).by(1)
    end

    it "takes no Credits" do
      place_order
      expect(user.credit_transactions).to be_empty
    end
  end

  context "with an offer without a price" do
    let(:offer) { create(:offer) }
    let(:shown_price) { "" }

    it_behaves_like "free of charge"
  end

  context "when Credits are off" do
    let(:shown_price) { "" }

    before do
      allow(Mp::Application.config).to receive(:credits)
        .and_return(Credits::Configuration.new("CREDITS_ENABLED" => "false"))
    end

    it_behaves_like "free of charge"
  end
end
