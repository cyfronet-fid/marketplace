# frozen_string_literal: true

require "rails_helper"
require "tmpdir"
require_relative "../../../lib/otel_logging/json_log_files"

RSpec.describe OtelLogging::JsonLogFiles do
  let(:directory) { Dir.mktmpdir }
  let(:json_log_files) do
    described_class.new(directory: directory, environments: %w[development test production], selection: selection)
  end
  let(:sizes) do
    Dir.children(directory).sort.index_with { |name| File.size(File.join(directory, name)) }
  end

  after { FileUtils.remove_entry(directory) }

  describe "#clear" do
    context "without a selection" do
      let(:selection) { nil }

      before do
        %w[development.jsonl test.jsonl staging.jsonl test.log].each do |name|
          File.write(File.join(directory, name), "entry\n")
        end

        json_log_files.clear
      end

      it "truncates the JSON log files of the environments" do
        expect(sizes.slice("development.jsonl", "test.jsonl")).to eq("development.jsonl" => 0, "test.jsonl" => 0)
      end

      it "keeps a JSON log file that is not of an environment" do
        expect(sizes["staging.jsonl"]).to eq(6)
      end

      it "keeps a text log file" do
        expect(sizes["test.log"]).to eq(6)
      end

      it "makes no file for an environment without a JSON log file" do
        expect(sizes).not_to have_key("production.jsonl")
      end
    end

    context "with a selection of environments" do
      let(:selection) { "test, production" }

      before do
        %w[development.jsonl test.jsonl production.jsonl].each do |name|
          File.write(File.join(directory, name), "entry\n")
        end

        json_log_files.clear
      end

      it "truncates the JSON log files of the selection" do
        expect(sizes.slice("test.jsonl", "production.jsonl")).to eq("test.jsonl" => 0, "production.jsonl" => 0)
      end

      it "keeps the JSON log file of a different environment" do
        expect(sizes["development.jsonl"]).to eq(6)
      end
    end

    context "with the selection all" do
      let(:selection) { "all" }

      before do
        %w[development.jsonl staging.jsonl test.jsonl.0 test.log].each do |name|
          File.write(File.join(directory, name), "entry\n")
        end

        json_log_files.clear
      end

      it "truncates each JSON log file of the directory" do
        expect(sizes.slice("development.jsonl", "staging.jsonl")).to eq("development.jsonl" => 0, "staging.jsonl" => 0)
      end

      it "keeps an old file of the rotation" do
        expect(sizes["test.jsonl.0"]).to eq(6)
      end

      it "keeps a text log file" do
        expect(sizes["test.log"]).to eq(6)
      end
    end
  end
end
