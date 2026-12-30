# frozen_string_literal: true

# The Session schema of the Backoffice API Contract, from a WebApi::SessionPresenter.
class WebApi::SessionSerializer
  include Alba::Resource

  attributes :authenticated, :csrf_token, :user

  one :node do
    attributes :name
  end

  nested :links do
    attributes :knowledge_hub, :privacy_policy
  end

  attributes :login_path, :logout_path
end
