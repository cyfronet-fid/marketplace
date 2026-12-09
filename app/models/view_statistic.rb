# frozen_string_literal: true

# The Views and visits of one Service, Provider or Bundle on one day, as read
# back from Matomo by Statistics::SyncViews (ADR-0007 D8, D9). The Statistics
# API sends a Service's views summed up as usage_counts_views (the stored
# counter) and its visits as usage_counts_unique_views
# (Statistics::VisitCounts).
class ViewStatistic < ApplicationRecord
  belongs_to :viewable, polymorphic: true
end
