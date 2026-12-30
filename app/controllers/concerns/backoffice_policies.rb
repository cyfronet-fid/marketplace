# frozen_string_literal: true

# Pundit's authorize, policy_scope and permitted_attributes look up the
# policies under app/policies/backoffice: the HTML backoffice and /web_api
# share one rule set while areas move to the React app.
module BackofficePolicies
  extend ActiveSupport::Concern

  def policy_scope(scope)
    super([:backoffice, scope])
  end

  def authorize(record, query = nil)
    super([:backoffice, record], query)
  end

  def permitted_attributes(record, action = action_name)
    super([:backoffice, record], action)
  end
end
