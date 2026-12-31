# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Breadcrumbs from the customization directory", :backend do
  let(:customization_dir) { Dir.mktmpdir("customization") }
  let(:breadcrumbs_file) { File.join(customization_dir, "config", "breadcrumbs", "marketplace.rb") }
  let!(:original_paths) { Gretel.breadcrumb_paths.dup }

  before do
    FileUtils.mkdir_p(File.dirname(breadcrumbs_file))
    File.write(breadcrumbs_file, <<~RUBY)
      crumb :marketplace_root do
        link "Customized start page", root_path
      end
    RUBY
    allow(Rails.application.config).to receive(:frontend_directories).and_return(
      Frontend::Directories.new(
        node_path: customization_dir,
        variant: "marketplace",
        root: Rails.root,
        customizable_by_nodes: true
      )
    )
    load Rails.root.join("config/initializers/breadcrumbs.rb")
    Gretel::Crumbs.reset!
    get about_path
  end

  after do
    Gretel.breadcrumb_paths = original_paths
    Gretel::Crumbs.reset!
    FileUtils.remove_entry(customization_dir)
  end

  it "replaces the crumb the customization redefines" do
    expect(response.body).to include("Customized start page")
  end

  it "keeps the crumbs the customization does not redefine" do
    expect(response.body).to include("About Marketplace")
  end
end
