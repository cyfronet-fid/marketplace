# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Ordering a bundle with Credit prices" do
  subject(:place_order) do
    post service_summary_path(bundle.service),
         params: { customizable_project_item: { project_id: project.id }, credit_price: shown_price }
  end

  let(:user) { create(:user) }
  let!(:project) { create(:project, user:) }
  # The external Offer can't be charged: it isn't ordered through the
  # Marketplace, yet holds a price.
  let(:bundle) do
    create(:bundle,
           main_offer: create(:offer, name: "Main", credit_price: main_price),
           offers: [create(:offer, name: "Storage", credit_price: 20),
                    build(:offer, internal: false, credit_price: 99).tap { |o| o.save(validate: false) }])
  end
  let(:main_price) { 30 }
  let(:shown_price) { "50" }

  before do
    allow(Mp::Application.config).to receive(:credits)
      .and_return(Credits::Configuration.new("CREDITS_ENABLED" => "true"))
    allow(Checkin::CheckVoMembership).to receive(:call).and_return(
      Checkin::CheckVoMembership::CheckResult.new(status: :member)
    )
    create(:credit_balance, user:, automatic_amount: 40, added_amount: 30,
                            period_started_at: 1.day.ago, period_ends_at: 89.days.from_now)
    sign_in(user)
    put service_choose_offer_path(bundle.service),
        params: { customizable_project_item: { offer_id: bundle.main_offer.iid, bundle_id: bundle.iid } }
  end

  context "with the offer-choosing step" do
    before { get service_choose_offer_path(bundle.service) }

    it "shows the total price of the bundle" do
      expect(response.parsed_body.css("[data-e2e='bundle-credit-price']").text.squish).to eq("Total: 50 Credits")
    end
  end

  context "with the order summary" do
    before { get service_summary_path(bundle.service) }

    it "shows the total price of the bundle and the balance" do
      expect(response.parsed_body.css("[data-e2e='order-credits']").css("dt, dd").map { |el| el.text.squish })
        .to eq(["Total price", "50 Credits", "Your Credit balance", "70 Credits"])
    end

    it "sends the total back with the Order" do
      expect(response.parsed_body.at_css("#order-form input[name='credit_price']")["value"]).to eq("50")
    end
  end

  context "with enough Credits for the total" do
    it "places every Order of the bundle" do
      expect { place_order }.to change(project.project_items, :count).by(3)
    end

    it "takes the total" do
      place_order
      expect(user.reload.credit_balance).to have_attributes(automatic_amount: 0, added_amount: 20)
    end
  end

  context "with My credits after the Order" do
    before do
      place_order
      get credits_path
    end

    it "shows a separate charge for each priced Order of the bundle" do
      rows = response.parsed_body.css("[data-e2e='credits-history'] tbody tr").first(2)
      expect(rows.map { |row| row.css("td").map { |cell| cell.text.squish }.values_at(0, 3, 4) })
        .to eq([["#{bundle.offers.find_by!(name: "Storage").service.name} Storage", "-20", "20"],
                ["#{bundle.main_offer.service.name} Main", "-30", "40"]])
    end
  end

  shared_examples "nothing ordered or charged" do
    it "places no Order of the bundle" do
      expect { place_order }.not_to change(ProjectItem, :count)
    end

    it "takes no Credits" do
      place_order
      expect(user.reload.credit_balance).to have_attributes(automatic_amount: 40, added_amount: 30)
    end

    it "records no charge" do
      place_order
      expect(user.credit_transactions.charge).to be_empty
    end
  end

  context "with too few Credits for the total" do
    let(:main_price) { 51 }
    let(:shown_price) { "71" }

    it_behaves_like "nothing ordered or charged"

    it "sends nothing to JIRA and no email" do
      expect { place_order }.not_to have_enqueued_job
    end

    it "tells the user the total and their balance" do
      place_order
      expect(response.parsed_body.css(".alert").text.squish)
        .to include("This Order costs 71 Credits, but your balance is 70 Credits.")
    end
  end

  # No input makes a bundled Order invalid, so its creation is made to fail.
  context "with a part of the bundle that can't be ordered" do
    before do
      storage_id = bundle.offers.find_by!(name: "Storage").id
      allow(ProjectItem).to receive(:create).and_wrap_original do |create, attributes|
        attributes[:offer_id] == storage_id ? ProjectItem.new : create.call(attributes)
      end
    end

    it_behaves_like "nothing ordered or charged"
  end

  context "with a total changed after the summary was shown" do
    before { bundle.offers.find_by!(name: "Storage").update!(credit_price: 25) }

    it_behaves_like "nothing ordered or charged"

    it "shows the summary again with the new total" do
      place_order
      expect(response.parsed_body.css("[data-e2e='order-credits'] dd").first.text.squish).to eq("55 Credits")
    end

    it "sends the new total back with the confirmed Order" do
      place_order
      expect(response.parsed_body.at_css("#order-form input[name='credit_price']")["value"]).to eq("55")
    end
  end

  context "with no priced Offer in the bundle" do
    let(:bundle) { create(:bundle, offers: [create(:offer), create(:offer)]) }
    let(:shown_price) { "" }

    it "shows no price on the summary" do
      get service_summary_path(bundle.service)
      expect(response.parsed_body.css("[data-e2e='order-credits']")).to be_empty
    end

    it "places every Order of the bundle" do
      expect { place_order }.to change(project.project_items, :count).by(3)
    end

    it "takes no Credits" do
      place_order
      expect(user.credit_transactions).to be_empty
    end
  end

  context "when Credits are off" do
    let(:shown_price) { "" }

    before do
      allow(Mp::Application.config).to receive(:credits)
        .and_return(Credits::Configuration.new("CREDITS_ENABLED" => "false"))
    end

    it "shows no price on the summary" do
      get service_summary_path(bundle.service)
      expect(response.parsed_body.css("[data-e2e='order-credits']")).to be_empty
    end

    it "places every Order of the bundle" do
      expect { place_order }.to change(project.project_items, :count).by(3)
    end

    it "takes no Credits" do
      place_order
      expect(user.credit_transactions).to be_empty
    end
  end
end
