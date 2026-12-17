# frozen_string_literal: true

Rails.application.reloader.to_prepare do
  ActiveStorage::Variation.prepend(Svg::RasterVariation)
end
