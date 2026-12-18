# frozen_string_literal: true

require "rails_helper"

# A page with an invalid image transformation gets the status 200. The error
# occurs only when the browser requests the image. Thus each example reads the
# address of the logo from the page and requests the logo.
RSpec.describe "Logo variants", :backend, type: :request do
  let(:png_logo) do
    {
      io: Rails.root.join("spec/fixtures/files/PhenoMeNal_logo.png").open,
      filename: "logo.png",
      content_type: "image/png"
    }
  end

  context "when the home page comes from the whitelabel frontend" do
    let!(:original_view_paths) { HomeController.view_paths }
    let!(:service) { create(:service) }
    let(:logo_url) { response.parsed_body.at_css(".popular-top img")["src"] }

    before do
      allow(Mp::Variant).to receive(:marketplace?).and_return(false)
      HomeController.prepend_view_path(Rails.root.join("customization/whitelabel/views"))
      # The images of the frontend are not in the asset paths of this process.
      ActionView::Base.unknown_asset_fallback = true
    end

    after do
      HomeController.view_paths = original_view_paths
      ActionView::Base.unknown_asset_fallback = false
    end

    context "when the logo of the service is a PNG file" do
      before do
        service.logo.attach(png_logo)
        get root_path
        get logo_url
        follow_redirect!
      end

      it "serves the logo" do
        expect(response).to have_http_status(:ok)
      end

      it "serves the logo as a PNG image" do
        expect(response.media_type).to eq("image/png")
      end
    end

    context "when the logo of the service is an SVG file" do
      let(:svg_blob) do
        ActiveStorage::Blob.create_and_upload!(
          io: Rails.root.join("spec/fixtures/files/PDB_logo_rect_medium.svg").open,
          filename: "logo.svg",
          content_type: "image/svg+xml"
        )
      end

      before do
        ActiveStorage::Attachment.create!(name: "logo", record: service, blob: svg_blob)
        get root_path
        get logo_url
        follow_redirect!
      end

      it "serves the logo" do
        expect(response).to have_http_status(:ok)
      end

      it "serves the logo as a PNG image" do
        expect(response.media_type).to eq("image/png")
      end
    end

    context "when the logo of the service has a format without variants" do
      let(:text_blob) do
        ActiveStorage::Blob.create_and_upload!(
          io: StringIO.new("not an image"),
          filename: "logo.txt",
          content_type: "text/plain"
        )
      end

      before do
        ActiveStorage::Attachment.create!(name: "logo", record: service, blob: text_blob)
        get root_path
      end

      it "shows the default image" do
        expect(logo_url).to include("/assets/eosc-img")
      end
    end
  end

  context "when the home page comes from the pl frontend" do
    let!(:original_view_paths) { HomeController.view_paths }
    let!(:service) { create(:service) }
    let(:logo_url) { response.parsed_body.at_css(".popular-top img")["src"] }

    before do
      allow(Mp::Variant).to receive(:marketplace?).and_return(false)
      HomeController.prepend_view_path(Rails.root.join("customization/pl/views"))
      # The images of the frontend are not in the asset paths of this process.
      ActionView::Base.unknown_asset_fallback = true
    end

    after do
      HomeController.view_paths = original_view_paths
      ActionView::Base.unknown_asset_fallback = false
    end

    context "when the logo of the service is a PNG file" do
      before do
        service.logo.attach(png_logo)
        get root_path
        get logo_url
        follow_redirect!
      end

      it "serves the logo" do
        expect(response).to have_http_status(:ok)
      end

      it "serves the logo as a PNG image" do
        expect(response.media_type).to eq("image/png")
      end
    end

    context "when the logo of the service is an SVG file" do
      let(:svg_blob) do
        ActiveStorage::Blob.create_and_upload!(
          io: Rails.root.join("spec/fixtures/files/PDB_logo_rect_medium.svg").open,
          filename: "logo.svg",
          content_type: "image/svg+xml"
        )
      end

      before do
        ActiveStorage::Attachment.create!(name: "logo", record: service, blob: svg_blob)
        get root_path
        get logo_url
        follow_redirect!
      end

      it "serves the logo" do
        expect(response).to have_http_status(:ok)
      end

      it "serves the logo as a PNG image" do
        expect(response.media_type).to eq("image/png")
      end
    end

    context "when the logo of the service has a format without variants" do
      let(:text_blob) do
        ActiveStorage::Blob.create_and_upload!(
          io: StringIO.new("not an image"),
          filename: "logo.txt",
          content_type: "text/plain"
        )
      end

      before do
        ActiveStorage::Attachment.create!(name: "logo", record: service, blob: text_blob)
        get root_path
      end

      it "shows the default image" do
        expect(logo_url).to include("/assets/eosc-img")
      end
    end
  end

  context "when a coordinator opens the backoffice dictionaries" do
    let(:coordinator) { create(:user, roles: [:coordinator]) }
    let(:category) { create(:category) }
    let(:scientific_domain) { create(:scientific_domain) }
    let(:logo_url) { response.parsed_body.at_css("img[src*='/representations/']")["src"] }

    before { login_as(coordinator) }

    context "when the page is the list of categories" do
      before do
        category.logo.attach(png_logo)
        get backoffice_other_settings_categories_path
        get logo_url
        follow_redirect!
      end

      it "serves the logo" do
        expect(response).to have_http_status(:ok)
      end
    end

    context "when the page is the page of a category" do
      before do
        category.logo.attach(png_logo)
        get backoffice_other_settings_category_path(category)
        get logo_url
        follow_redirect!
      end

      it "serves the logo" do
        expect(response).to have_http_status(:ok)
      end
    end

    context "when the page is the list of scientific domains" do
      before do
        scientific_domain.logo.attach(png_logo)
        get backoffice_other_settings_scientific_domains_path
        get logo_url
        follow_redirect!
      end

      it "serves the logo" do
        expect(response).to have_http_status(:ok)
      end
    end

    context "when the page is the page of a scientific domain" do
      before do
        scientific_domain.logo.attach(png_logo)
        get backoffice_other_settings_scientific_domain_path(scientific_domain)
        get logo_url
        follow_redirect!
      end

      it "serves the logo" do
        expect(response).to have_http_status(:ok)
      end
    end
  end

  # The pl frontend has its own copy of the two pages.
  context "when the backoffice dictionaries come from the pl frontend" do
    let!(:original_view_paths) { Backoffice::ApplicationController.view_paths }
    let(:coordinator) { create(:user, roles: [:coordinator]) }
    let(:logo_url) { response.parsed_body.at_css("img[src*='/representations/']")["src"] }

    before do
      Backoffice::ApplicationController.prepend_view_path(Rails.root.join("customization/pl/views"))
      login_as(coordinator)
    end

    after { Backoffice::ApplicationController.view_paths = original_view_paths }

    context "when the page is the page of a category" do
      let(:category) { create(:category) }

      before do
        category.logo.attach(png_logo)
        get backoffice_other_settings_category_path(category)
        get logo_url
        follow_redirect!
      end

      it "serves the logo" do
        expect(response).to have_http_status(:ok)
      end
    end

    context "when the page is the page of a scientific domain" do
      let(:scientific_domain) { create(:scientific_domain) }

      before do
        scientific_domain.logo.attach(png_logo)
        get backoffice_other_settings_scientific_domain_path(scientific_domain)
        get logo_url
        follow_redirect!
      end

      it "serves the logo" do
        expect(response).to have_http_status(:ok)
      end
    end
  end
end
