# frozen_string_literal: true

require "rails_helper"

RSpec.describe Frontend::NodeAssetsServer, :backend do
  let(:directory) { Pathname.new(Dir.mktmpdir("node")) }
  let(:assets) { Frontend::NodeAssets.new(directory) }
  let(:application) { ->(_env) { [404, { "content-type" => "text/plain" }, ["application"]] } }
  let(:client) { Rack::MockRequest.new(Rack::Lint.new(described_class.new(application, assets))) }

  before do
    FileUtils.mkdir_p([directory.join("images"), directory.join("views")])
    directory.join("images/hero image.png").write("hero")
    directory.join("custom.css").write("a {}")
    directory.join("views/secret.html.haml").write("view")
  end

  after { FileUtils.rm_rf(directory) }

  it "sends the stylesheet with its content type" do
    response = client.get(assets.stylesheet_path)

    expect([response.status, response.body, response.content_type]).to eq([200, "a {}", "text/css"])
  end

  it "sends an image with a space in its name" do
    expect(client.get(assets.image_path("hero image.png")).body).to eq("hero")
  end

  it "lets the browser keep a file with the current digest" do
    expect(client.get(assets.stylesheet_path)["cache-control"]).to include("immutable")
  end

  it "makes the browser ask again for a file without the current digest" do
    responses = [client.get("/node/custom.css"), client.get("/node/custom.css?v=old")]

    expect(responses.pluck("cache-control")).to all(eq("no-cache"))
  end

  %w[/node/views/secret.html.haml /node/images/../views/secret.html.haml /node/images/%2e%2e/views/secret.html.haml
     /node/missing.css /services].each do |path|
    it "gives the request for #{path} to the application" do
      expect(client.get(path).body).to eq("application")
    end
  end

  context "when the node has no directory" do
    let(:assets) { Frontend::NodeAssets.new(nil) }

    it "gives each request to the application" do
      expect(client.get("/node/custom.css").body).to eq("application")
    end
  end
end
