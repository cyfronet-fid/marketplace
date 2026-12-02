# frozen_string_literal: true

require "rails_helper"

RSpec.describe ProjectItem::AutoApprove, :backend do
  subject(:auto_approve) { described_class.new(project_item, configuration: configuration) }

  let(:offer) { create(:offer) }
  let(:project_item) { create(:project_item, offer: offer, status: "registered", status_type: :registered) }
  let(:configuration) do
    Accounting::Configuration.new("ACCOUNTING_ENABLED" => "true", "ACCOUNTING_OFFER_IDS" => offer.id.to_s)
  end

  context "with a registered order for a listed Offer" do
    it "approves the order" do
      auto_approve.call

      expect(project_item.reload).to have_attributes(status: "approved", status_type: "approved")
    end

    it "records the approval in the order history" do
      auto_approve.call

      expect(project_item.statuses.last).to have_attributes(status: "approved", status_type: "approved")
    end

    it "sends the approval e-mail" do
      expect { auto_approve.call }.to have_enqueued_mail(ProjectItemMailer, :approved).with(project_item)
    end
  end

  context "with a registered order for an unlisted Offer" do
    let(:configuration) do
      Accounting::Configuration.new("ACCOUNTING_ENABLED" => "true", "ACCOUNTING_OFFER_IDS" => (offer.id + 1).to_s)
    end

    it "leaves the order registered" do
      auto_approve.call

      expect(project_item.reload).to have_attributes(status: "registered", status_type: "registered")
    end

    it "sends no e-mail" do
      expect { auto_approve.call }.not_to have_enqueued_mail
    end
  end

  context "with Accounting disabled" do
    let(:configuration) do
      Accounting::Configuration.new("ACCOUNTING_ENABLED" => "false", "ACCOUNTING_OFFER_IDS" => offer.id.to_s)
    end

    it "leaves an order for a listed Offer registered" do
      auto_approve.call

      expect(project_item.reload).to have_attributes(status: "registered", status_type: "registered")
    end
  end

  context "with an order for a listed Offer that wasn't registered" do
    let(:project_item) { create(:project_item, offer: offer, status: "created", status_type: :created) }

    it "doesn't approve the order" do
      auto_approve.call

      expect(project_item.reload).to have_attributes(status: "created", status_type: "created")
    end
  end
end
