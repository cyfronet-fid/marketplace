# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Branding of a whitelabel node", :backend, type: :request do
  let(:directory) { Pathname.new(Dir.mktmpdir("node")) }
  let(:node_assets) { Frontend::NodeAssets.new(directory) }
  let!(:original_view_paths) { PagesController.view_paths }
  let!(:original_fallback) { ActionView::Base.unknown_asset_fallback }

  before do
    PagesController.prepend_view_path(Rails.root.join("customization/whitelabel/views"))
    # The images of the frontend are not in the asset paths of this process.
    ActionView::Base.unknown_asset_fallback = true
  end

  after do
    PagesController.view_paths = original_view_paths
    ActionView::Base.unknown_asset_fallback = original_fallback
    FileUtils.rm_rf(directory)
  end

  context "when the node has a logo and a stylesheet" do
    let(:logo_path) { node_assets.image_path("white-label-logo.png") }

    before do
      FileUtils.mkdir_p(directory.join("images"))
      directory.join("images/white-label-logo.png").write("logo")
      directory.join("images/favicon.ico").write("icon")
      directory.join("custom.css").write("a {}")
      allow(Rails.application.config).to receive(:node_assets).and_return(node_assets)
      get about_path
    end

    it "uses the logo of the node in the footer" do
      expect(response.parsed_body.css("footer img").pluck("src")).to include(a_string_ending_with(logo_path))
    end

    it "uses the logo of the node in the header" do
      style = response.parsed_body.css("head style").text

      expect(style).to match(/--node-logo: url\("[^"]*#{Regexp.escape(logo_path)}"\)/)
    end

    it "limits the size of the logo of the node in the footer" do
      selector = response.parsed_body.css("head style").text[/img\[src\*="([^"]+)"\] { max-width: 160px;/, 1]

      expect(response.parsed_body.css("footer img").pluck("src")).to include(a_string_including(selector))
    end

    it "uses the icon of the node" do
      expect(response.parsed_body.at_css("link[rel=icon]")["href"]).to end_with(node_assets.image_path("favicon.ico"))
    end

    it "loads the stylesheet of the node after the other stylesheets" do
      expect(response.parsed_body.css("link[rel=stylesheet]").last["href"]).to end_with(node_assets.stylesheet_path)
    end
  end

  context "when an image of the node has the name of a stylesheet or of a script of the build" do
    before do
      FileUtils.mkdir_p(directory.join("images"))
      directory.join("images/application.css").write("a {}")
      directory.join("images/application.js").write("alert(1)")
      allow(Rails.application.config).to receive(:node_assets).and_return(node_assets)
      get about_path
    end

    it "uses the stylesheet of the build" do
      hrefs = response.parsed_body.css("link[rel=stylesheet]").pluck("href")

      expect(hrefs).to be_present.and(all(satisfy { |href| href.exclude?("/node/") }))
    end

    it "uses the script of the build" do
      sources = response.parsed_body.css("script[src]").pluck("src")

      expect(sources).to be_present.and(all(satisfy { |source| source.exclude?("/node/") }))
    end
  end

  context "when the node has no directory" do
    let(:node_assets) { Frontend::NodeAssets.new(nil) }

    before do
      allow(Rails.application.config).to receive(:node_assets).and_return(node_assets)
      get about_path
    end

    it "uses the assets of the build" do
      expect(response.body).not_to include("/node/", "--node-logo")
    end
  end
end
