# frozen_string_literal: true

require "rails_helper"

RSpec.describe ImageHelper, :backend do
  describe ".to_base64" do
    subject(:base64) { described_class.to_base64(file.path) }

    let(:image) { %(<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"/>) }
    let(:file) do
      Tempfile
        .new(%w[logo .svg], binmode: true)
        .tap do |svg|
          svg.write(content)
          svg.close
        end
    end

    after { file.unlink }

    context "when the SVG file starts with the image" do
      let(:content) { image }

      it "gives the content type of an SVG image" do
        expect(base64).to start_with("data:image/svg+xml;base64,")
      end
    end

    context "when the SVG file starts with a byte order mark" do
      let(:content) { "\xEF\xBB\xBF".b + %(<?xml version="1.0"?>\n) + image }

      it "gives the content type of an SVG image" do
        expect(base64).to start_with("data:image/svg+xml;base64,")
      end
    end

    context "when the SVG file starts with an empty line" do
      let(:content) { "\n\n#{image}" }

      it "gives the content type of an SVG image" do
        expect(base64).to start_with("data:image/svg+xml;base64,")
      end
    end

    context "when the SVG file starts with a long comment" do
      let(:content) { %(<?xml version="1.0"?>\n<!-- #{"x" * 5000} -->\n#{image}) }

      it "gives the content type of an SVG image" do
        expect(base64).to start_with("data:image/svg+xml;base64,")
      end
    end
  end
end
