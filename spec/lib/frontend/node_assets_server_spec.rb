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

  it "serves an image with a UTF-8 filename through its encoded URL" do
    directory.join("images/Łódź.png").write("city")

    expect(client.get(assets.image_path("Łódź.png")).body).to eq("city")
  end

  it "revalidates even a versioned URL when the mounted file changes before restart" do
    url = assets.stylesheet_path
    original = client.get(url)
    directory.join("custom.css").write("b {}")
    updated = client.get(url)

    expect([original["cache-control"], updated["cache-control"], updated.body]).to eq(["no-cache", "no-cache", "b {}"])
  end

  it "does not cache an error when the mounted file disappears before restart" do
    url = assets.stylesheet_path
    directory.join("custom.css").delete
    response = client.get(url)

    expect([response.status, response["cache-control"]]).to eq([404, "no-store"])
  end

  it "makes the browser ask again for a file without the current digest" do
    responses = [client.get("/node/custom.css"), client.get("/node/custom.css?v=old")]

    expect(responses.pluck("cache-control")).to all(eq("no-cache"))
  end

  %w[/node/views/secret.html.haml /node/images/../views/secret.html.haml /node/images/%2e%2e/views/secret.html.haml
     /node/images/%FF.png /node/missing.css /services].each do |path|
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
