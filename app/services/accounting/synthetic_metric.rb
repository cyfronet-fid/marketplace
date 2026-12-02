# frozen_string_literal: true

module Accounting
  # The Metric an emulated provider reports for one approved order
  # (ADR-0008 D3, D9): CPU hours used in the last whole hour, tagged with
  # the Order ID. Demo tooling, removed once a real provider reports usage.
  class SyntheticMetric
    # Raised for an order without a positive "CPU hours" property: there is no
    # ordered amount to stay below.
    class NoCpuHours < StandardError
    end

    CPU_HOURS_LABEL = "CPU hours"
    # The share of the ordered CPU hours one Metric reports. It is below a tenth
    # and rounded down, so ten runs of accounting:emulate_usage stay below the
    # ordered total.
    USED_SHARE = (0.01...0.1)
    PERIOD = 1.hour

    def initialize(project_item, configuration: Mp::Application.config.accounting)
      @project_item = project_item
      @configuration = configuration
    end

    def payload
      period_end = Time.current.utc.beginning_of_hour

      {
        metric_definition_id: @configuration.metric_definition_id,
        time_period_start: (period_end - PERIOD).iso8601,
        time_period_end: period_end.iso8601,
        value: (ordered_cpu_hours * rand(USED_SHARE)).floor(2),
        order_id: order_id
      }
    end

    private

    # The Order ID (D4): iid alone is unique only within a project.
    def order_id
      "#{@project_item.project_id}-#{@project_item.iid}"
    end

    def ordered_cpu_hours
      property = @project_item.properties.find { |p| p["label"].to_s.casecmp?(CPU_HOURS_LABEL) }
      hours = property&.dig("value")
      return hours if hours.is_a?(Numeric) && hours.positive?

      raise NoCpuHours, "Order #{order_id} has no positive \"#{CPU_HOURS_LABEL}\" property"
    end
  end
end
