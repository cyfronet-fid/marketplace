# frozen_string_literal: true

# Extends ActiveStorage::Variation: an SVG image becomes a PNG image before vips
# resizes it. Vips cannot open an SVG image, see Svg::ConvertToPng.
#
# The type comes from the content of the file. If an SVG image is not recognized,
# vips rejects it.
module Svg::RasterVariation
  CONTENT_TYPE = "image/svg+xml"

  def transform(file, &)
    return super unless svg?(file)

    Tempfile.create(%w[svg .png], binmode: true) do |png|
      png.write(Svg::ConvertToPng.call(File.binread(file.path)))
      png.rewind
      super(png, &)
    end
  end

  private

  def svg?(file)
    path = Pathname.new(file.path)

    Marcel::MimeType.for(path, name: path.basename.to_s) == CONTENT_TYPE
  end
end
