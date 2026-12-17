# frozen_string_literal: true

module Frontend
  # Makes the asset helpers of the views use the images of the node first
  # (Frontend::NodeAssets). image_tag, image_url, favicon_link_tag and the other
  # helpers get the address of an image from compute_asset_path.
  module NodeImages
    def compute_asset_path(path, options = {})
      Rails.application.config.node_assets.image_path(path) || super
    end
  end
end
