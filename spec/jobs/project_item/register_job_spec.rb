# frozen_string_literal: true

require "rails_helper"

RSpec.describe ProjectItem::RegisterJob, :backend do
  let(:project) { create(:project, user: create(:user)) }

  context "with ProjectItem::Register stubbed" do
    let(:project_item) { create(:project_item, project: project) }
    let(:register_service) { instance_double(ProjectItem::Register, call: nil) }

    before { allow(ProjectItem::Register).to receive(:new).with(project_item, nil).and_return(register_service) }

    it "registers the order" do
      described_class.perform_now(project_item)

      expect(register_service).to have_received(:call)
    end

    it "re-raises the errors of ProjectItem::Register" do
      error = Jira::Client::JIRAIssueCreateError.new(project_item)
      allow(register_service).to receive(:call).and_raise(error)

      expect { described_class.perform_now(project_item) }.to raise_error(error)
    end
  end

  context "with Accounting listing the ordered Offer" do
    include_context "with Accounting settings"

    let(:offer) { create(:offer) }
    let(:project_item) { create(:project_item, project: project, offer: offer) }
    let(:jira_client) { instance_double(Jira::Client) }
    let(:accounted_offer_ids) { offer.id.to_s }

    before do
      allow(Mp::Application.config).to receive(:accounting).and_return(Accounting::Configuration.new(accounting_env))
      allow(Jira::Client).to receive(:new).and_return(jira_client)
      allow(jira_client).to receive(:create_service_issue).with(project_item)
                                                          .and_return(instance_double(JIRA::Resource::Issue, id: 1))
    end

    it "approves the order after JIRA registration" do
      described_class.perform_now(project_item)

      expect(project_item.reload).to have_attributes(status_type: "approved", issue_status: "jira_active")
    end

    it "sends the approval e-mail" do
      expect { described_class.perform_now(project_item) }.to have_enqueued_mail(ProjectItemMailer, :approved)
    end

    context "with Accounting disabled" do
      before { allow(Mp::Application.config).to receive(:accounting).and_return(Accounting::Configuration.new({})) }

      it "leaves the order registered after JIRA registration" do
        described_class.perform_now(project_item)

        expect(project_item.reload).to have_attributes(status_type: "registered", issue_status: "jira_active")
      end
    end

    it "doesn't approve the order when JIRA registration fails", :aggregate_failures do
      error = Jira::Client::JIRAProjectItemIssueCreateError.new(project_item, "key" => "can not have value X")
      allow(jira_client).to receive(:create_service_issue).with(project_item).and_raise(error)

      expect { described_class.perform_now(project_item) }.to raise_error(error)
      expect(project_item.reload).to have_attributes(status_type: "created", issue_status: "jira_errored")
    end
  end
end
