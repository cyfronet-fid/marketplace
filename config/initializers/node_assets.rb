# frozen_string_literal: true

require Rails.root.join("lib/frontend/node_images").to_s

# Prepended, not included: sprockets-rails includes its helper, which raises an
# error for an image that is not in the build, after the initializers.
ActiveSupport.on_load(:action_view) { prepend Frontend::NodeImages }
