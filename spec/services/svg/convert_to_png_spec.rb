# frozen_string_literal: true

require "rails_helper"

RSpec.describe Svg::ConvertToPng, :backend do
  subject(:image) { Vips::Image.new_from_buffer(described_class.call(svg), "") }

  let(:namespaces) { %(xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink") }

  context "when the content is an SVG image" do
    let(:svg) { Rails.root.join("spec/fixtures/files/PDB_logo_rect_medium.svg").binread }

    it "returns a PNG image" do
      expect(image.get("vips-loader")).to eq("pngload_buffer")
    end

    it "keeps the proportions in the maximum size" do
      expect(image.size).to eq([800, 600])
    end
  end

  context "when the SVG image has very large dimensions" do
    let(:svg) { "<svg #{namespaces} width='100000' height='100000'><rect width='100000' height='100000'/></svg>" }

    it "limits the size of the PNG image" do
      expect(image.size).to eq([800, 800])
    end
  end

  context "when the SVG image refers to a file of the server" do
    let(:file) { Rails.root.join("spec/fixtures/files/PhenoMeNal_logo.png") }
    let(:svg) do
      "<svg #{namespaces} width='50' height='50'>" \
        "<image xlink:href='file://#{file}' width='50' height='50'/></svg>"
    end

    it "does not read the file" do
      expect(image.max).to eq(0)
    end
  end

  context "when the content is not an SVG image" do
    let(:svg) { "not an image" }

    it "raises an error" do
      expect { image }.to raise_error(described_class::Error)
    end
  end

  context "when the conversion takes too much time" do
    let(:svg) { "<svg #{namespaces} width='50' height='50'></svg>" }

    before do
      stub_const("#{described_class}::COMMAND", %w[sleep 5])
      stub_const("#{described_class}::TTL", 0.1)
    end

    it "raises an error" do
      expect { image }.to raise_error(described_class::Error, /0.1 seconds/)
    end
  end

  context "when rsvg-convert is not installed" do
    let(:svg) { "<svg #{namespaces} width='50' height='50'></svg>" }

    before { stub_const("#{described_class}::COMMAND", %w[no-such-command]) }

    it "raises an error" do
      expect { image }.to raise_error(described_class::Error, /no-such-command/)
    end
  end
end
