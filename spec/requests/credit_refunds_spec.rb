# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Refunding rejected Orders" do
  include JiraHelper

  let(:user) { create(:user) }
  let(:project_item) do
    create(:project_item, issue_id: 5, status: "registered", status_type: :registered,
                          offer: create(:offer, offer_category: create(:service_category, name: "Compute")),
                          project: create(:project, user:))
  end
  let(:credits_enabled) { "true" }
  # The statuses JIRA moves the Order through: 8 is rejected, 10 closed and 5 to do.
  let(:jira_statuses) { [] }

  before do
    stub_jira
    allow(Mp::Application.config).to receive(:credits)
      .and_return(Credits::Configuration.new("CREDITS_ENABLED" => credits_enabled))
    create(:credit_balance, user:, automatic_amount: 70, added_amount: 0,
                            period_started_at: 10.days.ago, period_ends_at: 80.days.from_now)
    create(:credit_transaction, :charge, user:, project_item:, automatic_change: -30, balance_after: 70,
                                         created_at: 1.day.ago)
    jira_statuses.each do |status_id|
      post "#{api_webhooks_jira_url}?secret=secret&issue_id=5",
           params: create(:jira_webhook_response, issue_id: 5, issue_status: status_id)
    end
  end

  context "with an Order rejected through JIRA" do
    let(:jira_statuses) { [8] }

    it "returns the Credits" do
      expect(user.reload.credit_balance.automatic_amount).to eq(100)
    end
  end

  context "with My credits after the refund" do
    let(:jira_statuses) { [8] }

    before do
      sign_in(user)
      get credits_path
    end

    it "shows the refund with its resource, the Offer's category and the balance" do
      row = response.parsed_body.css("[data-e2e='credits-history'] tbody tr").first
      expect(row.css("td").map { |cell| cell.text.squish })
        .to eq(["Refund for #{project_item.service.name} #{project_item.offer.name}", "Compute",
                Time.zone.today.strftime("%d-%m-%Y"), "+30", "100"])
    end

    it "subtracts the refund from the Credits used in this period" do
      expect(response.parsed_body.css("[data-e2e='credits-card']").map { |card| card.text.squish })
        .to include("Credits used in this period 0")
    end
  end

  context "with an Order reopened and rejected again" do
    let(:jira_statuses) { [8, 5, 8] }

    it "refunds it once" do
      expect(user.reload.credit_balance.automatic_amount).to eq(100)
    end

    it "doesn't charge it again" do
      expect(user.credit_transactions.charge.count).to eq(1)
    end
  end

  context "with an Order closed through JIRA" do
    let(:jira_statuses) { [10] }

    it "refunds nothing" do
      expect(user.reload.credit_balance.automatic_amount).to eq(70)
    end
  end

  context "with an Order closed, reopened and rejected through JIRA" do
    let(:jira_statuses) { [10, 5, 8] }

    it "refunds nothing" do
      expect(user.reload.credit_balance.automatic_amount).to eq(70)
    end
  end

  context "with an Order rejected through the OMS API" do
    let(:oms_admin) { create(:user) }

    before do
      oms = create(:oms, administrators: [oms_admin])
      project_item.offer.update!(primary_oms: oms)
      patch api_v1_oms_project_project_item_path(oms, project_item.project, project_item.iid),
            params: { status: { value: "rejected", type: "rejected" } }.to_json,
            headers: { "X-User-Token" => oms_admin.authentication_token, "Content-Type" => "application/json" }
    end

    it "returns the Credits" do
      expect(user.reload.credit_balance.automatic_amount).to eq(100)
    end
  end

  context "when Credits are off" do
    let(:credits_enabled) { "false" }
    let(:jira_statuses) { [8] }

    it "still returns the Credits" do
      expect(user.reload.credit_balance.automatic_amount).to eq(100)
    end
  end
end
