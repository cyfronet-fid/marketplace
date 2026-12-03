# frozen_string_literal: true

require "rails_helper"

RSpec.describe Accounting::SyntheticMetric, :backend do
  subject(:payload) do
    described_class.new(project_item, configuration: Accounting::Configuration.new(accounting_env)).payload
  end

  include_context "with Accounting settings"

  let(:project) { create(:project) }
  let(:cpu_hours) do
    {
      id: "cpu",
      label: "CPU hours",
      type: "range",
      value_type: "integer",
      unit: "hours",
      config: { minimum: 1, maximum: 1000 },
      value: 100
    }
  end
  let(:project_item) do
    create(:project_item, project: project, status: "approved", status_type: :approved, properties: [cpu_hours])
  end

  before { travel_to Time.utc(2026, 12, 2, 10, 25) }

  it "reports CPU hours under the configured Metric Definition" do
    expect(payload).to include(metric_definition_id: "cpu-hours")
  end

  it "covers the last whole hour" do
    expect(payload).to include(time_period_start: "2026-12-02T09:00:00Z", time_period_end: "2026-12-02T10:00:00Z")
  end

  it "tags the Metric with the Order ID" do
    expect(payload).to include(order_id: "#{project.id}-#{project_item.iid}")
  end

  it "reports less than a tenth of the ordered CPU hours" do
    expect(payload[:value]).to be_between(1, 9.99)
  end

  it "leaves the user and group out" do
    expect(payload.keys).to contain_exactly(:metric_definition_id, :time_period_start, :time_period_end, :value,
                                            :order_id)
  end

  context "with an order without CPU hours" do
    let(:cpu_hours) { super().merge(label: "Storage", value: 100) }

    it "refuses to build a Metric" do
      expect { payload }.to raise_error(Accounting::SyntheticMetric::NoCpuHours, /CPU hours/)
    end
  end
end
