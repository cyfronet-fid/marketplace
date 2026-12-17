# frozen_string_literal: true

require "rails_helper"

RSpec.describe Frontend::Directories, :backend do
  subject(:directories) do
    described_class.new(
      node_path: node_path,
      variant: "whitelabel",
      root: root,
      customizable_by_nodes: customizable_by_nodes
    )
  end

  let(:customizable_by_nodes) { true }
  let(:root) { Pathname.new(Dir.mktmpdir("repository")) }
  let(:variant_directory) { root.join("customization/whitelabel") }
  let(:node_directory) { Pathname.new(Dir.mktmpdir("node")) }

  before { FileUtils.mkdir_p(variant_directory.join("views")) }

  after { FileUtils.rm_rf([root, node_directory]) }

  context "when the node has no directory" do
    let(:node_path) { nil }

    it "has the frontend of the variant only" do
      expect(directories.to_a).to eq([variant_directory])
    end
  end

  context "when the path of the node is empty" do
    let(:node_path) { "" }

    it "has the frontend of the variant only" do
      expect(directories.to_a).to eq([variant_directory])
    end
  end

  context "when the node has a directory" do
    let(:node_path) { node_directory.to_s }

    it "puts the directory of the node before the frontend of the variant" do
      expect(directories.to_a).to eq([node_directory, variant_directory])
    end

    it "gives the directory of the node" do
      expect(directories.node).to eq(node_directory)
    end

    context "when the variant does not accept a directory of a node" do
      let(:customizable_by_nodes) { false }

      it "raises an error with the names of the variable and of the variant" do
        expect { directories }.to raise_error(described_class::Error, /CUSTOMIZATION_PATH.*whitelabel/)
      end
    end
  end

  context "when the path of the node is the frontend of the variant" do
    let(:node_path) { "#{variant_directory}/" }

    it "has the directory one time" do
      expect(directories.to_a).to eq([variant_directory])
    end

    it "has no directory of a node" do
      expect(directories.node).to be_nil
    end

    context "when the variant does not accept a directory of a node" do
      let(:customizable_by_nodes) { false }

      it "has the frontend of the variant" do
        expect(directories.to_a).to eq([variant_directory])
      end
    end
  end

  context "when the directory of the node does not exist" do
    let(:node_path) { node_directory.join("missing").to_s }

    it "raises an error with the name of the variable" do
      expect { directories }.to raise_error(described_class::Error, /CUSTOMIZATION_PATH/)
    end
  end

  context "when the variant has no frontend of its own" do
    let(:node_path) { nil }

    before { FileUtils.rm_rf(variant_directory) }

    it "has no directory" do
      expect(directories.to_a).to be_empty
    end
  end

  describe "#paths" do
    let(:node_path) { node_directory.to_s }

    context "when the two directories have the subdirectory" do
      before { FileUtils.mkdir_p(node_directory.join("views")) }

      it "puts the subdirectory of the node first" do
        expect(directories.paths("views")).to eq([node_directory.join("views"), variant_directory.join("views")])
      end
    end

    context "when only the frontend of the variant has the subdirectory" do
      it "has the subdirectory of the variant" do
        expect(directories.paths("views")).to eq([variant_directory.join("views")])
      end
    end
  end

  describe "#files" do
    let(:node_path) { node_directory.to_s }

    before do
      [node_directory, variant_directory].each do |directory|
        FileUtils.mkdir_p(directory.join("config/locales"))
        FileUtils.touch(directory.join("config/locales/en.yml"))
      end
    end

    it "puts the file of the node last, because the last loaded file wins" do
      expect(directories.files("config/locales/**/*.yml")).to eq(
        [variant_directory.join("config/locales/en.yml"), node_directory.join("config/locales/en.yml")]
      )
    end
  end
end
