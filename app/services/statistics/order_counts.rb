# frozen_string_literal: true

module Statistics
  # The number of Orders of each Service, Datasources included (ADR-0007
  # D26, D30), which ESS sends as usage_counts_downloads. An Order is a
  # Project item whose order type was "order required" when it was created,
  # internal or external, whatever its status. A Project item keeps that
  # order type, so a later change to its Offer doesn't change past counts.
  # Statistics::CountsByService tells which Service an Order counts toward.
  class OrderCounts < ApplicationService
    # With created_in, a range of dates, only the Orders created on those days;
    # with per, a Statistics::Periods, those of each period.
    def initialize(services, created_in: nil, per: nil)
      super()
      @services = services
      @created_in = created_in
      @per = per
    end

    # { service id => Orders }, 0 for a Service without any, in one query;
    # with per, { service id => [Orders of each period] }.
    # ProjectItem.orderable doesn't fit: it filters on an Offer status that
    # Project items don't have.
    def call
      CountsByService.call(@services, ProjectItem.order_required.joins(:offer), created_in: @created_in, per: @per)
    end
  end
end
