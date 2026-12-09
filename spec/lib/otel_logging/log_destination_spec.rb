# frozen_string_literal: true

require "rails_helper"
require "tmpdir"
require_relative "../../../lib/otel_logging/log_option"
require_relative "../../../lib/otel_logging/log_destination"

RSpec.describe OtelLogging::LogDestination do
  let(:log_destination) { described_class.new(log_option, config, **outputs) }
  let(:outputs) { { output: StringIO.new, error_output: StringIO.new } }
  let(:log_path) { File.join(Dir.mktmpdir, "test.jsonl") }

  describe "#logger" do
    context "with the output option" do
      let(:log_option) { instance_double(OtelLogging::LogOption, stdout?: true) }
      let(:config) { instance_double(Rails::Application::Configuration) }

      before do
        allow(config).to receive(:default_log_file)
        log_destination.logger(->(_severity, _time, _progname, message) { "entry: #{message}\n" }).warn("text")
      end

      it "writes the entry with the formatter to the output of the process" do
        expect(outputs[:output].string).to eq("entry: text\n")
      end

      it "does not open the log file" do
        expect(config).not_to have_received(:default_log_file)
      end

      it "writes no entry to the error output" do
        expect(outputs[:error_output].string).to be_empty
      end
    end

    context "with the file option" do
      let(:log_option) { instance_double(OtelLogging::LogOption, stdout?: false) }
      let(:config) do
        instance_double(
          Rails::Application::Configuration,
          default_log_file: File.new(log_path, "a").tap { |file| file.sync = true },
          log_file_size: nil
        )
      end

      before do
        log_destination.logger(->(_severity, _time, _progname, message) { "entry: #{message}\n" }).warn("text")
      end

      after { FileUtils.remove_entry(File.dirname(log_path)) }

      it "writes the entry with the formatter to the log file" do
        expect(File.read(log_path)).to eq("entry: text\n")
      end

      it "writes no entry to the output of the process" do
        expect(outputs[:output].string).to be_empty
      end
    end

    context "with the file option and a size limit of the log file in the configuration" do
      let(:log_option) { instance_double(OtelLogging::LogOption, stdout?: false) }
      let(:config) do
        instance_double(
          Rails::Application::Configuration,
          default_log_file: File.new(log_path, "a").tap { |file| file.sync = true },
          log_file_size: 10
        )
      end

      before do
        logger = log_destination.logger(->(_severity, _time, _progname, message) { "entry: #{message}\n" })
        logger.warn("first text")
        logger.warn("second text")
      end

      after { FileUtils.remove_entry(File.dirname(log_path)) }

      it "moves the entries over the limit to an old file" do
        expect(File.read("#{log_path}.0")).to eq("entry: first text\n")
      end

      it "writes the next entry to the log file, without a header line" do
        expect(File.read(log_path)).to eq("entry: second text\n")
      end
    end

    # Each entry is over the limit, thus each entry makes a new file. Eight
    # entries need the log file and seven old files.
    context "with the file option and more entries than the old files hold" do
      let(:log_option) { instance_double(OtelLogging::LogOption, stdout?: false) }
      let(:config) do
        instance_double(
          Rails::Application::Configuration,
          default_log_file: File.new(log_path, "a").tap { |file| file.sync = true },
          log_file_size: 10
        )
      end

      before do
        logger = log_destination.logger(->(_severity, _time, _progname, message) { "entry: #{message}\n" })
        1.upto(8) { |number| logger.warn("text #{number}") }
      end

      after { FileUtils.remove_entry(File.dirname(log_path)) }

      it "keeps five old files" do
        expect(Dir["#{log_path}.*"]).to match_array(%w[0 1 2 3 4].map { |number| "#{log_path}.#{number}" })
      end

      it "keeps the newest entry in the log file" do
        expect(File.read(log_path)).to eq("entry: text 8\n")
      end

      it "keeps the oldest entry of the old files in the last old file" do
        expect(File.read("#{log_path}.4")).to eq("entry: text 3\n")
      end
    end

    context "with the file option and no size limit of the log file in the configuration" do
      let(:log_option) { instance_double(OtelLogging::LogOption, stdout?: false) }
      let(:config) do
        instance_double(
          Rails::Application::Configuration,
          default_log_file: File.new(log_path, "a").tap { |file| file.sync = true },
          log_file_size: nil
        )
      end

      before do
        logger = log_destination.logger(->(_severity, _time, _progname, message) { "entry: #{message}\n" })
        logger.warn("first text")
        logger.warn("second text")
      end

      after { FileUtils.remove_entry(File.dirname(log_path)) }

      it "keeps all entries in the log file" do
        expect(File.read(log_path)).to eq("entry: first text\nentry: second text\n")
      end

      it "makes no old file" do
        expect(File).not_to exist("#{log_path}.0")
      end
    end

    context "with the file option and a log file that cannot open" do
      let(:log_option) { instance_double(OtelLogging::LogOption, stdout?: false) }
      let(:config) { instance_double(Rails::Application::Configuration, log_file_size: nil) }

      before do
        allow(config).to receive(:default_log_file).and_raise(Errno::EACCES)
        log_destination.logger(->(_severity, _time, _progname, message) { "entry: #{message}\n" }).warn("text")
      end

      it "writes the entry to the error output" do
        expect(outputs[:error_output].string).to eq("entry: text\n")
      end

      it "writes no entry to the output of the process" do
        expect(outputs[:output].string).to be_empty
      end
    end
  end
end
