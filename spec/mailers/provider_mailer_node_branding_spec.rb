# frozen_string_literal: true

require "rails_helper"

RSpec.describe ProviderMailer, :backend, type: :mailer do
  let(:directory) { Pathname.new(Dir.mktmpdir("node")) }
  let(:assets) { Frontend::NodeAssets.new(directory) }
  let(:provider) { build_stubbed(:provider) }

  around do |example|
    view_paths = described_class.view_paths
    asset_host = described_class.asset_host
    described_class.view_paths = [Rails.root.join("customization/whitelabel/views"), Rails.root.join("app/views")]
    described_class.asset_host = "https://node.example.org"
    example.run
  ensure
    described_class.view_paths = view_paths
    described_class.asset_host = asset_host
  end

  before do
    directory.join("images").mkpath
    directory.join("images/white-label-logo.png").write("logo")
    allow(Rails.configuration).to receive(:node_assets).and_return(assets)
  end

  after { FileUtils.rm_rf(directory) }

  it "renders the whitelabel logo with the mailer asset host and the node digest" do
    mail = described_class.new_question("recipient@example.org", "Author", "author@example.org", "Question", provider)
    logo = Capybara.string(mail.html_part.body.decoded).find("img")

    expect(logo[:src]).to eq("https://node.example.org#{assets.image_path("white-label-logo.png")}")
  end
end
