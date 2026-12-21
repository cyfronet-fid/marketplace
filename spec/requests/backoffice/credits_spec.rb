# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Backoffice: Credits", :backend do
  let(:coordinator) { create(:user, roles: [:coordinator]) }
  let(:user) { create(:user, first_name: "Ada", last_name: "Lovelace", email: "ada@example.org") }
  let(:page) do
    raise "#{request.path} answered #{response.status}" unless [200, 422].include?(response.status)

    response.parsed_body
  end

  context "when Credits are on" do
    before do
      allow(Mp::Application.config).to receive(:credits)
        .and_return(Credits::Configuration.new("CREDITS_ENABLED" => "true"))
    end

    context "with a coordinator searching by email" do
      let(:found_users) do
        page.css("[data-e2e='credit-users'] tbody tr").map { |row| row.css("td").map { |cell| cell.text.squish } }
      end

      before do
        user
        # Emails are unique only on pl, and only by validation, so a duplicate is built without it.
        build(:user, first_name: "Other", last_name: "Ada", email: "ada@example.org").save!(validate: false)
        create(:user, email: "bob@example.org")
        sign_in(coordinator)
        get backoffice_credits_path(email: " ADA@example.ORG ")
      end

      it "lists every user with the email, ignoring case" do
        expect(found_users.map(&:first)).to contain_exactly("Ada Lovelace", "Other Ada")
      end

      it "links each user to their Credits" do
        expect(page.css("[data-e2e='credit-users'] a").pluck("href")).to include(backoffice_user_credits_path(user))
      end
    end

    context "with a coordinator opening a user's Credits" do
      let(:cards) do
        page.css("[data-e2e='credits-card']").to_h { |card| card.css("dt, dd").map { |el| el.text.squish } }
      end
      let(:history) do
        page.css("[data-e2e='credits-history'] tbody tr").map { |row| row.css("td").map { |cell| cell.text.squish } }
      end

      before do
        create(:credit_balance, user:, automatic_amount: 1000, added_amount: 50,
                                period_started_at: Time.zone.local(2026, 12, 1),
                                period_ends_at: Time.zone.local(2027, 3, 1))
        create(:credit_transaction, user:, created_at: Time.zone.local(2026, 12, 1))
        create(:credit_transaction, :adjustment, user:, added_change: 50, balance_after: 1050,
                                                 reason: "Project grant", coordinator:,
                                                 created_at: Time.zone.local(2026, 12, 2))
        sign_in(coordinator)
        get backoffice_user_credits_path(user)
      end

      it "shows the balance by kind of Credits and the end of the Credit period" do
        expect(cards).to eq("Available credits" => "1050", "Automatic credits" => "1000", "Added credits" => "50",
                            "Credit period ends" => "01-03-2027")
      end

      it "shows the history with the reason and the coordinator of each Credit adjustment" do
        expect(history).to eq(
          [["02-12-2026", "Credit adjustment", "+50", "1050", "Project grant", coordinator.full_name],
           ["01-12-2026", "Automatic credits", "+1000", "1000", "", ""]]
        )
      end
    end

    context "with a coordinator adjusting a user's Credits" do
      let(:cards) do
        page.css("[data-e2e='credits-card']").to_h { |card| card.css("dt, dd").map { |el| el.text.squish } }
      end
      let(:form_errors) { page.css("[data-e2e='credit-adjustment'] .invalid-feedback").map { |el| el.text.squish } }

      before do
        create(:credit_balance, user:, automatic_amount: 1000, added_amount: 50,
                                period_started_at: 1.day.ago, period_ends_at: 89.days.from_now)
        sign_in(coordinator)
      end

      it "adds Added credits and shows them" do
        patch backoffice_user_credits_path(user),
              params: { credit_adjustment: { amount: "25", reason: "Project grant" } }
        follow_redirect!

        expect(cards).to include("Available credits" => "1075", "Added credits" => "75")
      end

      it "deducts Added credits first, then Automatic credits" do
        patch backoffice_user_credits_path(user), params: { credit_adjustment: { amount: "-80", reason: "Correction" } }

        expect(user.reload.credit_balance).to have_attributes(added_amount: 0, automatic_amount: 970)
      end

      it "shows the form again with the errors of an invalid Credit adjustment" do
        patch backoffice_user_credits_path(user), params: { credit_adjustment: { amount: "1.5", reason: "" } }

        expect([response.status, form_errors]).to eq([422, ["must be an integer", "can't be blank"]])
      end
    end

    context "with a coordinator deducting more than the balance" do
      let(:form_errors) { page.css("[data-e2e='credit-adjustment'] .invalid-feedback").map { |el| el.text.squish } }

      before do
        create(:credit_balance, user:, automatic_amount: 1000, added_amount: 50)
        sign_in(coordinator)
        patch backoffice_user_credits_path(user),
              params: { credit_adjustment: { amount: "-1051", reason: "Correction" } }
      end

      it "refuses it with a message" do
        expect([response.status, form_errors]).to eq([422, ["can't deduct more than the balance"]])
      end

      it "keeps the balance" do
        expect(user.reload.credit_balance).to have_attributes(added_amount: 50, automatic_amount: 1000)
      end
    end

    context "with a coordinator adding Credits to a user who hasn't visited since Credits were switched on" do
      before do
        sign_in(coordinator)
        patch backoffice_user_credits_path(user), params: { credit_adjustment: { amount: "40", reason: "Welcome" } }
      end

      it "gives Added credits without starting the Credit period" do
        expect(user.reload.credit_balance).to have_attributes(added_amount: 40, automatic_amount: 0,
                                                              period_started_at: nil)
      end
    end

    it "links to the Credits from the backoffice menu of a coordinator" do
      sign_in(coordinator)
      get backoffice_statistics_path

      expect(page.css("a").pluck("href")).to include(backoffice_credits_path)
    end

    {
      "an admin" => { roles: [:admin] },
      "an executive" => { roles: [:executive] }
    }.each do |who, attributes|
      context "with #{who}" do
        before { sign_in(create(:user, **attributes)) }

        it "has no link in the backoffice menu" do
          get backoffice_statistics_path

          expect(page.css("a").pluck("href")).not_to include(backoffice_credits_path)
        end

        it "refuses the search" do
          get backoffice_credits_path(email: user.email)

          expect(response).to redirect_to(root_path(anchor: ""))
        end

        it "refuses to change a balance" do
          patch backoffice_user_credits_path(user), params: { credit_adjustment: { amount: "40", reason: "Gift" } }

          expect(user.reload.credit_balance).to be_nil
        end
      end
    end

    context "with a provider data administrator" do
      let(:data_administrator) { create(:user) }

      before do
        create(:provider, data_administrators: [build(:data_administrator, email: data_administrator.email)])
        sign_in(data_administrator)
      end

      it "refuses a user's Credits" do
        get backoffice_user_credits_path(user)

        expect(response).to redirect_to(root_path(anchor: ""))
      end
    end
  end

  # A pl deployment serves its views through CUSTOMIZATION_PATH. whitelabel's
  # layout needs its images, which a test can't compile.
  context "with the pl views" do
    around do |example|
      view_paths = Backoffice::ApplicationController.view_paths
      Backoffice::ApplicationController.prepend_view_path(Rails.root.join("customization/pl/views"))
      example.run
    ensure
      Backoffice::ApplicationController.view_paths = view_paths
    end

    before do
      allow(Mp::Application.config).to receive(:credits)
        .and_return(Credits::Configuration.new("CREDITS_ENABLED" => "true"))
      allow(Mp::Variant).to receive(:pl?).and_return(true)
      sign_in(coordinator)
    end

    it "links to the Credits from the backoffice menu" do
      get backoffice_statistics_path

      expect(page.css("a").pluck("href")).to include(backoffice_credits_path)
    end

    it "shows a user's Credits" do
      get backoffice_user_credits_path(user)

      expect(page.css("[data-e2e='credits-card'] dd").map(&:text)).to eq(["0", "0", "0", "Not started"])
    end
  end

  context "when Credits are off" do
    before do
      allow(Mp::Application.config).to receive(:credits).and_return(Credits::Configuration.new({}))
      sign_in(coordinator)
    end

    it "has no link in the backoffice menu" do
      get backoffice_statistics_path

      expect(page.css("a").pluck("href")).not_to include(backoffice_credits_path)
    end

    it "has no search page" do
      get backoffice_credits_path

      expect(response).to have_http_status(:not_found)
    end

    it "has no page of a user's Credits" do
      get backoffice_user_credits_path(user)

      expect(response).to have_http_status(:not_found)
    end
  end
end
