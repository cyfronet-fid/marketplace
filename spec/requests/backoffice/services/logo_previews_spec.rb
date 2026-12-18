# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Logo preview of a service", :backend, type: :request do
  let(:service) { create(:service) }
  let(:preview) { Vips::Image.new_from_buffer(response.body, "") }

  before do
    login_as(create(:user, roles: [:coordinator]))
    put backoffice_service_path(service),
        params: {
          commit: "Preview",
          service: {
            name: service.name,
            logo: Rack::Test::UploadedFile.new(file, content_type)
          }
        }
    get backoffice_service_logo_preview_path(service)
  end

  context "when the new logo is a PNG file" do
    let(:file) { Rails.root.join("spec/fixtures/files/PhenoMeNal_logo.png") }
    let(:content_type) { "image/png" }

    it "sends the logo as a PNG image" do
      expect(response.media_type).to eq("image/png")
    end

    it "limits the size of the logo" do
      expect(preview.width).to eq(180)
    end
  end

  context "when the new logo is an SVG file" do
    let(:file) { Rails.root.join("spec/fixtures/files/PDB_logo_rect_medium.svg") }
    let(:content_type) { "image/svg+xml" }

    it "sends the logo as a PNG image" do
      expect(response.media_type).to eq("image/png")
    end

    it "limits the size of the logo" do
      expect(preview.size).to eq([160, 120])
    end
  end

  context "when the new logo is an SVG file with a byte order mark" do
    let(:svg_with_mark) do
      Tempfile
        .new(%w[logo .svg], binmode: true)
        .tap do |svg|
          svg.write("\xEF\xBB\xBF".b + Rails.root.join("spec/fixtures/files/PDB_logo_rect_medium.svg").binread)
          svg.close
        end
    end
    let(:file) { svg_with_mark.path }
    let(:content_type) { "image/svg+xml" }

    after { svg_with_mark.unlink }

    it "sends the logo as a PNG image" do
      expect(response.media_type).to eq("image/png")
    end

    it "limits the size of the logo" do
      expect(preview.size).to eq([160, 120])
    end
  end
end
