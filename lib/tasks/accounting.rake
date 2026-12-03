# frozen_string_literal: true

namespace :accounting do
  # Demo tooling (ADR-0008 D9): not scheduled, and removed once a real provider reports usage.
  desc "Act as the emulated demo provider: post one synthetic CPU-hours Metric for each approved order " \
       "of the Offers in ACCOUNTING_OFFER_IDS, tagged with its Order ID"
  task emulate_usage: :environment do
    configuration = Mp::Application.config.accounting
    abort "Accounting usage emulation skipped: ACCOUNTING_ENABLED is not true" unless configuration.enabled?

    client = Accounting::Client.new(configuration:)
    ProjectItem.approved.where(offer_id: configuration.offer_ids).find_each do |order|
      metric = Accounting::SyntheticMetric.new(order, configuration:).payload
      client.create_metric(configuration.installation_id, metric)
      puts "Order #{metric[:order_id]}: sent #{metric[:value]} CPU hours " \
           "for #{metric[:time_period_start]} to #{metric[:time_period_end]}"
    rescue Accounting::SyntheticMetric::NoCpuHours => e
      warn "Skipped: #{e.message}"
    end
  end
end
