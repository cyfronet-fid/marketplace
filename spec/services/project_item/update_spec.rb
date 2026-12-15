# frozen_string_literal: true

require "rails_helper"

RSpec.describe ProjectItem::Update, :backend do
  let(:project_item) { create(:project_item, status: "registered", status_type: :registered) }
  let(:balance) { project_item.user.credit_balance }

  before do
    create(:credit_balance, user: project_item.user, automatic_amount: 70, period_started_at: 1.day.ago,
                            period_ends_at: 89.days.from_now)
    create(:credit_transaction, :charge, user: project_item.user, project_item:, automatic_change: -30,
                                         balance_after: 70)
  end

  context "when the update rejects a charged Order" do
    it "refunds the Order" do
      expect { described_class.call(project_item, status: "rejected", status_type: :rejected) }
        .to change { balance.reload.automatic_amount }.from(70).to(100)
    end

    it "returns true" do
      expect(described_class.call(project_item, status: "rejected", status_type: :rejected)).to be(true)
    end
  end

  context "when the update changes the Order to another status" do
    it "doesn't refund the Order" do
      expect { described_class.call(project_item, status: "in_progress", status_type: :in_progress) }
        .not_to(change { CreditTransaction.refund.count })
    end
  end

  context "when the Order is invalid" do
    it "returns false and refunds nothing" do
      result = described_class.call(project_item, status: "rejected", status_type: :rejected, deployment_link: "x")

      expect([result, CreditTransaction.refund.count]).to eq([false, 0])
    end
  end

  context "when the refund fails" do
    before { allow(Credits::Refund).to receive(:call).and_raise(ActiveRecord::RecordInvalid) }

    it "raises the error" do
      expect { described_class.call(project_item, status: "rejected", status_type: :rejected) }
        .to raise_error(ActiveRecord::RecordInvalid)
    end

    it "keeps the Order as it was" do
      suppress(ActiveRecord::RecordInvalid) do
        described_class.call(project_item, status: "rejected", status_type: :rejected)
      end

      expect(project_item.reload.status_type).to eq("registered")
    end
  end

  context "when the change of status is rolled back" do
    before do
      ProjectItem.transaction do
        described_class.call(project_item, status: "rejected", status_type: :rejected)
        raise ActiveRecord::Rollback
      end
    end

    it "keeps no refund" do
      expect(CreditTransaction.refund).to be_empty
    end
  end
end
