# frozen_string_literal: true

require "rails_helper"
require "tmpdir"

# The log options of config/application.rb, in a process of its own. Each
# example starts a new process in the test environment, with the two log
# variables of the context. The process does the initialization of Rails. Then
# the process writes one entry with the Sidekiq logger and one entry with the
# Rails logger. The examples read the output of the process and log/test.log.
# The token in the two entries identifies the entries of one process. The
# level of the entries is WARN: the test environment does not write the
# entries below the level.
RSpec.describe Mp::Application do
  let(:token) { SecureRandom.hex(8) }
  let(:output_path) { File.join(Dir.mktmpdir, "output.log") }
  let(:lines) do
    {
      file: Rails.root.join("log/test.log").binread.lines.select { |line| line.include?(token) },
      output: File.readlines(output_path).select { |line| line.include?(token) }
    }
  end

  before { FileUtils.touch(Rails.root.join("log/test.log")) }

  after { FileUtils.remove_entry(File.dirname(output_path)) }

  describe "the log option of a web process" do
    let(:script) { <<~RUBY }
      require File.expand_path("config/environment")
      Sidekiq.logger.warn("sidekiq #{token}")
      Rails.logger.warn("rails #{token}")
    RUBY

    context "without the log variables" do
      before do
        system(
          { "RAILS_LOG_FORMAT" => nil, "RAILS_LOG_TO_STDOUT" => nil },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          exception: true
        )
      end

      it "writes the entry of Rails as a text line to the log file" do
        expect(lines[:file]).to eq(["rails #{token}\n"])
      end

      it "writes the entry of Sidekiq as a text line to the output of the process" do
        expect(lines[:output]).to contain_exactly(a_string_ending_with(": sidekiq #{token}\n"))
      end
    end

    context "with RAILS_LOG_TO_STDOUT=true only" do
      before do
        system(
          { "RAILS_LOG_FORMAT" => nil, "RAILS_LOG_TO_STDOUT" => "true" },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          exception: true
        )
      end

      it "writes the entry of Rails as a text line to the log file" do
        expect(lines[:file]).to eq(["rails #{token}\n"])
      end

      it "writes the entry of Sidekiq as a text line to the output of the process" do
        expect(lines[:output]).to contain_exactly(a_string_ending_with(": sidekiq #{token}\n"))
      end
    end

    context "with RAILS_LOG_FORMAT=json" do
      let(:entries) do
        lines.transform_values { |list| list.map { |line| JSON.parse(line).values_at("service.name", "body") } }
      end

      before do
        system(
          { "RAILS_LOG_FORMAT" => "json", "RAILS_LOG_TO_STDOUT" => nil },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          exception: true
        )
      end

      it "writes the entries of Sidekiq and of Rails as JSON objects to the log file" do
        expect(entries[:file]).to eq([["web", "sidekiq #{token}"], ["web", "rails #{token}"]])
      end

      it "writes no entry to the output of the process" do
        expect(lines[:output]).to be_empty
      end
    end

    context "with RAILS_LOG_FORMAT=json and RAILS_LOG_TO_STDOUT=true" do
      let(:entries) do
        lines.transform_values { |list| list.map { |line| JSON.parse(line).values_at("service.name", "body") } }
      end

      before do
        system(
          { "RAILS_LOG_FORMAT" => "json", "RAILS_LOG_TO_STDOUT" => "true" },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          exception: true
        )
      end

      it "writes the entries of Sidekiq and of Rails as JSON objects to the output of the process" do
        expect(entries[:output]).to eq([["web", "sidekiq #{token}"], ["web", "rails #{token}"]])
      end

      it "writes no entry to the log file" do
        expect(lines[:file]).to be_empty
      end
    end
  end

  # The script does the steps of Sidekiq::CLI#boot_application. After these
  # steps Sidekiq.server? is true. Thus the Sidekiq.configure_server blocks
  # run, and the after_initialize hook of Sidekiq adds the Sidekiq logger to
  # the Rails logger when the two loggers are different. With the JSON
  # entries, the initializer otel_logging.sidekiq_logger gives the Rails
  # logger to Sidekiq before the hook: each entry shows one time.
  describe "the log option of a Sidekiq worker" do
    let(:script) { <<~RUBY }
      require "sidekiq/cli"
      require "rails"
      require "sidekiq/rails"
      require File.expand_path("config/environment")
      Sidekiq.logger.warn("sidekiq #{token}")
      Rails.logger.warn("rails #{token}")
    RUBY

    context "without the log variables" do
      before do
        system(
          { "RAILS_LOG_FORMAT" => nil, "RAILS_LOG_TO_STDOUT" => nil },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          exception: true
        )
      end

      it "writes the entry of Rails as a text line to the log file" do
        expect(lines[:file]).to eq(["rails #{token}\n"])
      end

      it "writes the entries of Sidekiq and of Rails as text lines to the output of the process" do
        expect(lines[:output]).to match([a_string_ending_with(": sidekiq #{token}\n"), /: rails #{token}\n\z/])
      end
    end

    context "with RAILS_LOG_TO_STDOUT=true only" do
      before do
        system(
          { "RAILS_LOG_FORMAT" => nil, "RAILS_LOG_TO_STDOUT" => "true" },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          exception: true
        )
      end

      it "writes the entry of Rails as a text line to the log file" do
        expect(lines[:file]).to eq(["rails #{token}\n"])
      end

      it "writes the entries of Sidekiq and of Rails as text lines to the output of the process" do
        expect(lines[:output]).to match([a_string_ending_with(": sidekiq #{token}\n"), /: rails #{token}\n\z/])
      end
    end

    context "with RAILS_LOG_FORMAT=json" do
      let(:entries) do
        lines.transform_values { |list| list.map { |line| JSON.parse(line).values_at("service.name", "body") } }
      end

      before do
        system(
          { "RAILS_LOG_FORMAT" => "json", "RAILS_LOG_TO_STDOUT" => nil },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          exception: true
        )
      end

      it "writes each entry of Sidekiq and of Rails one time as a JSON object to the log file" do
        expect(entries[:file]).to eq([["worker", "sidekiq #{token}"], ["worker", "rails #{token}"]])
      end

      it "writes no entry to the output of the process" do
        expect(lines[:output]).to be_empty
      end
    end

    context "with RAILS_LOG_FORMAT=json and RAILS_LOG_TO_STDOUT=true" do
      let(:entries) do
        lines.transform_values { |list| list.map { |line| JSON.parse(line).values_at("service.name", "body") } }
      end

      before do
        system(
          { "RAILS_LOG_FORMAT" => "json", "RAILS_LOG_TO_STDOUT" => "true" },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          exception: true
        )
      end

      it "writes each entry of Sidekiq and of Rails one time as a JSON object to the output of the process" do
        expect(entries[:output]).to eq([["worker", "sidekiq #{token}"], ["worker", "rails #{token}"]])
      end

      it "writes no entry to the log file" do
        expect(lines[:file]).to be_empty
      end
    end
  end
end
