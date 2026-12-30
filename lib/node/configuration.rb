# frozen_string_literal: true

module Node
  # The name of this Node and the links of its forms, read from the NODE_*
  # env vars. config/application.rb builds it once at boot as config.node; no
  # other code reads NODE_*.
  #
  # config/application.rb requires this file before autoloading exists, so
  # lib/node is outside Zeitwerk.
  class Configuration
    # The name of a Node without NODE_NAME, per deployment variant.
    DEFAULT_NAMES = { marketplace: "EOSC Marketplace", pl: "EOSC PL", whitelabel: "White Label Marketplace" }.freeze

    # knowledge_hub_url and privacy_policy_url are nil when the Node has not set them.
    attr_reader :name, :knowledge_hub_url, :privacy_policy_url

    def initialize(env, variant:)
      @name = env["NODE_NAME"].presence || DEFAULT_NAMES.fetch(variant.to_sym)
      @knowledge_hub_url = env["NODE_KNOWLEDGE_HUB_URL"].presence
      @privacy_policy_url = env["NODE_PRIVACY_POLICY_URL"].presence
    end
  end
end
