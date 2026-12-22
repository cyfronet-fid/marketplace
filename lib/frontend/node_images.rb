# frozen_string_literal: true

module Frontend
  # Makes the asset helpers of the views use the images of the node first
  # (Frontend::NodeAssets). image_tag, image_url, favicon_link_tag and the other
  # helpers get the address of an image from compute_asset_path.
  #
  # A stylesheet or a script comes from the build, also when an image of the
  # node has the same name.
  module NodeImages
    # The types of the helpers that give an image. A helper without a type, for
    # example asset_path, has the type nil.
    IMAGE_TYPES = [nil, :image].freeze

    def compute_asset_path(path, options = {})
      return super unless IMAGE_TYPES.include?(options[:type])

      Rails.application.config.node_assets.image_path(path) || super
    end
  end
end
