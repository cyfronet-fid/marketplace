# frozen_string_literal: true

require "rails_helper"
require "tmpdir"
require_relative "../../../lib/otel_logging/log_option"
require_relative "../../../lib/otel_logging/log_destination"
require_relative "../../../lib/otel_logging/sidekiq_logger"

RSpec.describe OtelLogging::SidekiqLogger do
  let(:sidekiq_config) { Sidekiq::Config.new }
  let(:outputs) { { output: StringIO.new, error_output: StringIO.new } }
  let(:log_path) { File.join(Dir.mktmpdir, "production.log") }
  let(:application_logger) do
    config = instance_double(Rails::Application::Configuration, log_file_size: nil)
    allow(config).to receive(:default_log_file) { File.new(log_path, "a").tap { |file| file.sync = true } }
    ActiveSupport::BroadcastLogger.new(
      OtelLogging::LogDestination.new(log_option, config, **outputs).logger(
        ->(_severity, _time, _progname, message) { "entry: #{message}\n" }
      )
    )
  end

  describe "#use" do
    context "with the file option" do
      let(:log_option) { instance_double(OtelLogging::LogOption, grafana?: false) }

      before do
        described_class.new(sidekiq_config).use(application_logger)
        sidekiq_config.logger.info("start")
      end

      after { FileUtils.remove_entry(File.dirname(log_path)) }

      it "makes the logger of the application the logger of Sidekiq" do
        expect(sidekiq_config.logger).to equal(application_logger)
      end

      it "writes the entry of Sidekiq to the log file" do
        expect(File.read(log_path)).to eq("entry: start\n")
      end

      it "writes no entry of Sidekiq to the output of the process" do
        expect(outputs[:output].string).to be_empty
      end
    end

    context "with the Grafana option" do
      let(:log_option) { instance_double(OtelLogging::LogOption, grafana?: true) }

      before do
        described_class.new(sidekiq_config).use(application_logger)
        sidekiq_config.logger.info("start")
      end

      after { FileUtils.remove_entry(File.dirname(log_path)) }

      it "makes the logger of the application the logger of Sidekiq" do
        expect(sidekiq_config.logger).to equal(application_logger)
      end

      it "writes the entry of Sidekiq to the output of the process" do
        expect(outputs[:output].string).to eq("entry: start\n")
      end

      it "writes no entry of Sidekiq to the log file" do
        expect(File).not_to exist(log_path)
      end
    end
  end
end
