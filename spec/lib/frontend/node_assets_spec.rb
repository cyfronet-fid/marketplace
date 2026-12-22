# frozen_string_literal: true

require "rails_helper"

RSpec.describe Frontend::NodeAssets, :backend do
  subject(:assets) { described_class.new(directory) }

  let(:directory) { Pathname.new(Dir.mktmpdir("node")) }

  before do
    FileUtils.mkdir_p([directory.join("images/home"), directory.join("views")])
    directory.join("images/logo.png").write("logo")
    directory.join("images/home/hero image.png").write("hero")
    directory.join("views/secret.html.haml").write("view")
  end

  after { FileUtils.rm_rf(directory) }

  it "gives the address of an image with the digest of its content" do
    expect(assets.image_path("logo.png")).to eq("/node/images/logo.png?v=#{Digest::SHA256.hexdigest("logo").first(16)}")
  end

  it "encodes the name of an image in a subdirectory" do
    expect(assets.image_path("home/hero image.png")).to start_with("/node/images/home/hero%20image.png?v=")
  end

  it "has no address for an image that the node does not have" do
    expect(assets.image_path("missing.png")).to be_nil
  end

  it "has no address for a stylesheet that the node does not have" do
    expect(assets.stylesheet_path).to be_nil
  end

  it "gives the address of the stylesheet" do
    directory.join("custom.css").write("a {}")

    expect(assets.stylesheet_path).to start_with("/node/custom.css?v=")
  end

  it "does not include the other files of the directory" do
    expect(assets).not_to include("views/secret.html.haml")
  end

  context "when the node has no directory" do
    subject(:assets) { described_class.new(nil) }

    it "has no assets" do
      expect([assets.stylesheet_path, assets.image_path("logo.png")]).to all(be_nil)
    end
  end
end
