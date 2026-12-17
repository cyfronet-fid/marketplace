# frozen_string_literal: true

require "rails_helper"

RSpec.describe LogoAttachable, :backend do
  let(:service) { create(:service) }
  let(:stored_logo) { service.reload.logo }

  describe "#update_logo!" do
    context "when the logo is a PNG file" do
      let(:file) { Rails.root.join("spec/fixtures/files/PhenoMeNal_logo.png") }

      before { service.update_logo!("filename" => "logo.png", "base64" => ImageHelper.to_base64(file.to_s)) }

      it "stores the content of the file" do
        expect(stored_logo.download).to eq(file.binread)
      end
    end

    context "when the logo is an SVG file" do
      let(:file) { Rails.root.join("spec/fixtures/files/PDB_logo_rect_medium.svg") }

      before { service.update_logo!("filename" => "logo.svg", "base64" => ImageHelper.to_base64(file.to_s)) }

      it "stores a PNG image" do
        expect(stored_logo.content_type).to eq("image/png")
      end

      it "gives the file the extension of the PNG image" do
        expect(stored_logo.filename.to_s).to eq("logo.png")
      end

      it "stores an image that vips can read" do
        expect(Vips::Image.new_from_buffer(stored_logo.download, "").size).to eq([800, 600])
      end
    end
  end

  describe "#logo_variable" do
    context "when the logo is an SVG file" do
      before do
        service.logo.attach(
          io: Rails.root.join("spec/fixtures/files/PDB_logo_rect_medium.svg").open,
          filename: "logo.svg",
          content_type: "image/svg+xml"
        )
      end

      it "accepts the logo" do
        expect(service).to be_valid
      end
    end

    context "when the logo is not an image" do
      before { service.logo.attach(io: StringIO.new("text"), filename: "logo.txt", content_type: "text/plain") }

      it "rejects the logo" do
        expect(service).not_to be_valid
      end
    end
  end
end
