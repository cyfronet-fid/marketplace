# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Credits" do
  let(:user) { create(:user) }
  let(:page) do
    raise "#{request.path} answered #{response.status}" unless response.ok?

    response.parsed_body
  end
  # The marketplace layout's user menu is the EOSC Commons header, whose links come as JSON.
  let(:menu_links) do
    commons_tabs = page.css("eosc-common-main-header[custom-tabs]").flat_map do |header|
      JSON.parse(header["custom-tabs"])
    end
    page.css("a").pluck("href") + commons_tabs.flat_map { |tab| tab["links"].pluck("href") }
  end
  let(:cards) { page.css("[data-e2e='credits-card']").to_h { |card| card.css("dt, dd").map { |el| el.text.squish } } }
  let(:history) do
    page.css("[data-e2e='credits-history'] tbody tr").map { |row| row.css("td").map { |cell| cell.text.squish } }
  end

  context "when Credits are on" do
    before do
      allow(Mp::Application.config).to receive(:credits)
        .and_return(Credits::Configuration.new("CREDITS_ENABLED" => "true"))
    end

    context "with a signed-in user's first request" do
      before do
        sign_in(user)
        get favourites_path
      end

      it "gives the Automatic credits" do
        expect(user.reload.credit_balance).to have_attributes(automatic_amount: 1000, added_amount: 0)
      end

      # The User tab of the EOSC Commons header, maintained outside this repository, links to My credits.
      # The whitelabel layout has no EOSC Commons header: its own navbar links to My credits.
      it "leaves the link out of the header's Provider tab", variant: :marketplace do
        expect(menu_links).not_to include(credits_path)
      end
    end

    context "with My credits a day after the first signed-in request" do
      before do
        sign_in(user)
        travel_to(Time.zone.local(2026, 12, 10, 9)) { get favourites_path }
        # The signed-in session has timed out by then.
        sign_in(user)
        travel_to(Time.zone.local(2026, 12, 11, 9)) { get credits_path }
      end

      it "shows the balance, the Credits used and the days until renewal" do
        expect(cards).to eq(
          "Available credits" => "1000",
          "Credits used in this period" => "0",
          "Days until renewal" => "89"
        )
      end

      it "shows the grant in the history" do
        expect(history).to eq([["Automatic credits", "—", "10-12-2026", "+1000", "1000"]])
      end
    end

    context "with My credits a day after the Credit period ended" do
      before do
        offer = create(:offer, service: create(:service, name: "Compute cloud"), name: "Small VM",
                               offer_category: create(:service_category, name: "Compute"))
        project_item = create(:project_item, offer:, project: create(:project, user:))
        sign_in(user)
        travel_to(Time.zone.local(2026, 12, 10, 9)) { get favourites_path }
        travel_to(Time.zone.local(2027, 1, 10, 9)) do
          user.credit_balance.update!(automatic_amount: 700)
          create(:credit_transaction, :charge, user:, project_item:, automatic_change: -300, balance_after: 700)
        end
        sign_in(user)
        travel_to(Time.zone.local(2027, 3, 11, 9)) { get credits_path }
      end

      it "shows the new balance and Credit period" do
        expect(cards).to eq(
          "Available credits" => "1000",
          "Credits used in this period" => "0",
          "Days until renewal" => "89"
        )
      end

      it "shows the expiry and the new grant in the history" do
        expect(history.first(2)).to eq([["Automatic credits", "—", "11-03-2027", "+1000", "1000"],
                                        ["Expired Automatic credits", "—", "11-03-2027", "-700", "0"]])
      end

      it "keeps the history of the ended Credit period" do
        expect(history.drop(2)).to eq([["Compute cloud Small VM", "Compute", "10-01-2027", "-300", "700"],
                                       ["Automatic credits", "—", "10-12-2026", "+1000", "1000"]])
      end
    end

    context "with a signed-out visitor" do
      it "creates no balance" do
        expect { get favourites_path }.not_to change(CreditBalance, :count)
      end

      it "asks to sign in for My credits" do
        get credits_path

        expect(response).to redirect_to(user_checkin_omniauth_authorize_path)
      end
    end

    context "with Credits spent and refunded in this period" do
      before do
        sign_in(user)
        get favourites_path
        charge = create(:credit_transaction, :charge, user:, automatic_change: -300, balance_after: 700)
        create(:credit_transaction, :charge, user:, automatic_change: -100, balance_after: 600)
        create(:credit_transaction, :refund, user:, project_item: charge.project_item, automatic_change: 300,
                                             balance_after: 900)
        get credits_path
      end

      it "counts charges minus refunds as used" do
        expect(cards["Credits used in this period"]).to eq("100")
      end
    end

    context "with more transactions than fit on a page" do
      before do
        sign_in(user)
        get favourites_path
        travel(1.minute)
        create_list(:credit_transaction, 25, :adjustment, user:, balance_after: 1001)
      end

      it "shows 20 transactions on the first page, the newest first" do
        get credits_path

        expect(history.map(&:first)).to eq(["Credit adjustment Correction"] * 20)
      end

      it "shows the older ones on the next page" do
        get credits_path(page: 2)

        expect(history.map(&:first)).to eq((["Credit adjustment Correction"] * 5) + ["Automatic credits"])
      end
    end

    context "with a Credit adjustment" do
      before do
        coordinator = create(:user, first_name: "Grace", last_name: "Hopper", roles: [:coordinator])
        sign_in(user)
        travel_to(Time.zone.local(2026, 12, 10, 9)) { get favourites_path }
        travel_to(Time.zone.local(2026, 12, 11, 9)) do
          Credits::Adjustment.call(user, amount: 50, reason: "Project grant", coordinator:)
          # The signed-in session has timed out by then.
          sign_in(user)
          get credits_path
        end
      end

      it "shows the change and its reason" do
        expect(history.first).to eq(["Credit adjustment Project grant", "—", "11-12-2026", "+50", "1050"])
      end

      it "doesn't show who made it" do
        expect(page.text).not_to include("Hopper")
      end
    end

    context "with another user's Credits" do
      before do
        create(:credit_transaction, :adjustment, added_change: 50, balance_after: 50)
        sign_in(user)
        get credits_path
      end

      it "shows only the user's own history" do
        expect(history.map(&:first)).to eq(["Automatic credits"])
      end
    end
  end

  context "when Credits are off" do
    before do
      allow(Mp::Application.config).to receive(:credits).and_return(Credits::Configuration.new({}))
      sign_in(user)
    end

    it "creates no balance" do
      expect { get favourites_path }.not_to change(CreditBalance, :count)
    end

    it "has no link in the user menu" do
      get favourites_path

      expect(menu_links).not_to include(credits_path)
    end

    it "has no My credits page" do
      get credits_path

      expect(response).to have_http_status(:not_found)
    end
  end
end
