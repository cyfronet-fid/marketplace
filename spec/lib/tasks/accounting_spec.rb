# frozen_string_literal: true

require "rails_helper"

describe "rake accounting:emulate_usage", :backend, type: :task do
  include_context "with Accounting settings"

  let(:accounted_offer_ids) { approved_order.offer_id.to_s }
  let(:cpu_hours) do
    {
      id: "cpu",
      label: "CPU hours",
      type: "range",
      value_type: "integer",
      unit: "hours",
      config: { minimum: 1, maximum: 1000 },
      value: 20
    }
  end
  let!(:approved_order) do
    create(:project_item, status: "approved", status_type: :approved, properties: [cpu_hours])
  end
  let(:approved_order_id) { "#{approved_order.project_id}-#{approved_order.iid}" }

  before do
    task.reenable
    allow(Mp::Application.config).to receive(:accounting).and_return(Accounting::Configuration.new(accounting_env))
    stub_request(:post, "https://proxy.example.org/auth/realms/core/protocol/openid-connect/token").to_return(
      status: 200,
      body: { access_token: "access-token", expires_in: 300 }.to_json,
      headers: { "Content-Type" => "application/json" }
    )
    stub_request(:post, %r{/installations/installation-1/metrics\z}).to_return(
      status: 201,
      body: { id: "metric-1" }.to_json,
      headers: { "Content-Type" => "application/json" }
    )
  end

  it "preloads the Rails environment" do
    expect(task.prerequisites).to include "environment"
  end

  it "posts a Metric tagged with the Order ID of an approved order" do
    task.invoke

    expect(a_request(:post, %r{/installations/installation-1/metrics\z})
      .with(body: hash_including("order_id" => approved_order_id, "metric_definition_id" => "cpu-hours")))
      .to have_been_made
  end

  it "posts less than the ordered CPU hours" do
    task.invoke

    expect(a_request(:post, %r{/installations/installation-1/metrics\z}).with do |request|
      JSON.parse(request.body)["value"] < 20
    end).to have_been_made
  end

  it "names the orders it reported for" do
    expect { task.invoke }.to output(/#{approved_order_id}/).to_stdout
  end

  it "skips orders that aren't approved and orders for unlisted Offers" do
    create(:project_item, offer: approved_order.offer, status: "registered", status_type: :registered,
                          properties: [cpu_hours])
    create(:project_item, status: "approved", status_type: :approved, properties: [cpu_hours])

    task.invoke

    expect(a_request(:post, %r{/installations/installation-1/metrics\z})).to have_been_made.once
  end

  context "with an approved order without CPU hours" do
    let(:cpu_hours) { super().merge(label: "Storage") }

    it "skips the order and says so" do
      expect { task.invoke }.to output(/#{approved_order_id}.*CPU hours/).to_stderr
    end

    it "posts nothing for it" do
      task.invoke

      expect(a_request(:post, %r{/installations/installation-1/metrics\z})).not_to have_been_made
    end
  end

  context "with Accounting disabled" do
    let(:accounting_env) { super().merge("ACCOUNTING_ENABLED" => "false") }

    # Without stubs, a request would fail the example with a WebMock error
    # instead of the SystemExit of abort.
    before { WebMock.reset! }

    it "stops with a message, before it asks Accounting" do
      expect { task.invoke }.to raise_error(SystemExit).and output(/ACCOUNTING_ENABLED is not true/).to_stderr
    end
  end
end
