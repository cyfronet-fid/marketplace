# frozen_string_literal: true

require "rails_helper"

RSpec.describe Infrastructure::ProjectItemStatus, type: :service do
  let(:project_item) { create(:project_item, status: "created", status_type: :created) }

  describe ".ready!" do
    before { described_class.ready!(project_item, "https://hub.example.com") }

    it "marks the project item ready with the deployment link" do
      expect(project_item.reload).to have_attributes(
        status_type: "ready",
        status: "Deployment ready at https://hub.example.com",
        deployment_link: "https://hub.example.com"
      )
    end
  end

  # A deployment that fails rejects the Order in the Marketplace itself.
  describe ".rejected! of a charged Order" do
    before do
      create(:credit_balance, user: project_item.user, automatic_amount: 70, period_started_at: 1.day.ago,
                              period_ends_at: 89.days.from_now)
      create(:credit_transaction, :charge, user: project_item.user, project_item:, automatic_change: -30,
                                           balance_after: 70)
      described_class.rejected!(project_item, "Deployment failed")
    end

    it "refunds the Order" do
      expect(project_item.user.credit_balance.reload.automatic_amount).to eq(100)
    end
  end

  describe ".rejected!" do
    before do
      project_item.update!(deployment_link: "https://hub.example.com")
      described_class.rejected!(project_item, "Deployment failed: boom. Please contact support.")
    end

    it "marks the project item rejected with the message" do
      expect(project_item.reload).to have_attributes(
        status_type: "rejected",
        status: "Deployment failed: boom. Please contact support."
      )
    end

    it "removes the link to the failed deployment" do
      expect(project_item.reload.deployment_link).to be_nil
    end
  end

  describe ".closed!" do
    before { described_class.closed!(project_item) }

    it "marks the project item closed" do
      expect(project_item.reload).to have_attributes(status_type: "closed", status: "Infrastructure has been destroyed")
    end
  end
end
