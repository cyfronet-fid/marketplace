# frozen_string_literal: true

# Approves a registered order for an accounted Offer without the provider acting
# on it (ADR-0008 D8). MVP demo behaviour: ACCOUNTING_OFFER_IDS must never list
# real Offers, where approval is the provider's decision.
class ProjectItem::AutoApprove
  def initialize(project_item, configuration: Mp::Application.config.accounting)
    @project_item = project_item
    @configuration = configuration
  end

  def call
    return false unless @project_item.registered? && @configuration.accounted_offer?(@project_item.offer)

    @project_item.new_status!(status: "approved", status_type: :approved)
  end
end
