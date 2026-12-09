# frozen_string_literal: true

require "rails_helper"
require "tmpdir"

# The log options of config/application.rb, in a process of its own. Each
# example starts a new process in the test environment, with the log variable
# of the context. The process does the initialization of Rails. Then the
# process writes one entry with the Sidekiq logger and one entry with the
# Rails logger. The examples read the output of the process, log/test.jsonl
# and log/test.log. The token in the two entries identifies the entries of one
# process. The level of the entries is WARN: the test environment does not
# write the entries below the level.
#
# Each context gives a value to RAILS_LOG_TO_STDOUT. The new process loads the
# .env files, and dotenv does not change a variable that the process has. The
# empty value has the result of no variable. Thus a value in a .env file of
# the developer does not change the result of an example. The spec of
# OtelLogging::LogOption has the example without the variable.
RSpec.describe Mp::Application do
  let(:token) { SecureRandom.hex(8) }
  let(:output_path) { File.join(Dir.mktmpdir, "output.log") }
  let(:lines) do
    {
      file: Rails.root.join("log/test.jsonl").binread.lines.select { |line| line.include?(token) },
      text_file: Rails.root.join("log/test.log").binread.lines.select { |line| line.include?(token) },
      output: File.readlines(output_path).select { |line| line.include?(token) }
    }
  end
  let(:entries) do
    lines.transform_values { |list| list.map { |line| JSON.parse(line).values_at("service.name", "body") } }
  end

  before do
    FileUtils.touch(Rails.root.join("log/test.jsonl"))
    FileUtils.touch(Rails.root.join("log/test.log"))
  end

  after { FileUtils.remove_entry(File.dirname(output_path)) }

  describe "the log option of a web process" do
    let(:script) { <<~RUBY }
      require File.expand_path("config/environment")
      Sidekiq.logger.warn("sidekiq #{token}")
      Rails.logger.warn("rails #{token}")
    RUBY

    context "with an empty RAILS_LOG_TO_STDOUT" do
      before do
        system(
          { "RAILS_LOG_TO_STDOUT" => "" },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          exception: true
        )
      end

      it "writes the entries of Sidekiq and of Rails as JSON objects to log/test.jsonl" do
        expect(entries[:file]).to eq([["web", "sidekiq #{token}"], ["web", "rails #{token}"]])
      end

      it "writes no entry to the output of the process" do
        expect(lines[:output]).to be_empty
      end

      it "writes no entry to log/test.log" do
        expect(lines[:text_file]).to be_empty
      end
    end

    context "with RAILS_LOG_TO_STDOUT=false" do
      before do
        system(
          { "RAILS_LOG_TO_STDOUT" => "false" },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          exception: true
        )
      end

      it "writes the entries of Sidekiq and of Rails as JSON objects to log/test.jsonl" do
        expect(entries[:file]).to eq([["web", "sidekiq #{token}"], ["web", "rails #{token}"]])
      end

      it "writes no entry to the output of the process" do
        expect(lines[:output]).to be_empty
      end

      it "writes no entry to log/test.log" do
        expect(lines[:text_file]).to be_empty
      end
    end

    context "with RAILS_LOG_TO_STDOUT=true" do
      before do
        system(
          { "RAILS_LOG_TO_STDOUT" => "true" },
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

      it "writes no entry to log/test.jsonl" do
        expect(lines[:file]).to be_empty
      end

      it "writes no entry to log/test.log" do
        expect(lines[:text_file]).to be_empty
      end
    end

    # The JSON entries do not depend on a format variable.
    context "with RAILS_LOG_FORMAT=text" do
      before do
        system(
          { "RAILS_LOG_TO_STDOUT" => "", "RAILS_LOG_FORMAT" => "text" },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          exception: true
        )
      end

      it "writes the entries of Sidekiq and of Rails as JSON objects to log/test.jsonl" do
        expect(entries[:file]).to eq([["web", "sidekiq #{token}"], ["web", "rails #{token}"]])
      end
    end
  end

  # The script does the steps of Sidekiq::CLI#boot_application. After these
  # steps Sidekiq.server? is true. Thus the Sidekiq.configure_server blocks
  # run, and the after_initialize hook of Sidekiq adds the Sidekiq logger to
  # the Rails logger when the two loggers are different. The initializer
  # otel_logging.sidekiq_logger gives the Rails logger to Sidekiq before the
  # hook: each entry shows one time.
  describe "the log option of a Sidekiq worker" do
    let(:script) { <<~RUBY }
      require "sidekiq/cli"
      require "rails"
      require "sidekiq/rails"
      require File.expand_path("config/environment")
      Sidekiq.logger.warn("sidekiq #{token}")
      Rails.logger.warn("rails #{token}")
    RUBY

    context "with an empty RAILS_LOG_TO_STDOUT" do
      before do
        system(
          { "RAILS_LOG_TO_STDOUT" => "" },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          exception: true
        )
      end

      it "writes each entry of Sidekiq and of Rails one time as a JSON object to log/test.jsonl" do
        expect(entries[:file]).to eq([["worker", "sidekiq #{token}"], ["worker", "rails #{token}"]])
      end

      it "writes no entry to the output of the process" do
        expect(lines[:output]).to be_empty
      end

      it "writes no entry to log/test.log" do
        expect(lines[:text_file]).to be_empty
      end
    end

    context "with RAILS_LOG_TO_STDOUT=false" do
      before do
        system(
          { "RAILS_LOG_TO_STDOUT" => "false" },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          exception: true
        )
      end

      it "writes each entry of Sidekiq and of Rails one time as a JSON object to log/test.jsonl" do
        expect(entries[:file]).to eq([["worker", "sidekiq #{token}"], ["worker", "rails #{token}"]])
      end

      it "writes no entry to the output of the process" do
        expect(lines[:output]).to be_empty
      end

      it "writes no entry to log/test.log" do
        expect(lines[:text_file]).to be_empty
      end
    end

    context "with RAILS_LOG_TO_STDOUT=true" do
      before do
        system(
          { "RAILS_LOG_TO_STDOUT" => "true" },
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

      it "writes no entry to log/test.jsonl" do
        expect(lines[:file]).to be_empty
      end

      it "writes no entry to log/test.log" do
        expect(lines[:text_file]).to be_empty
      end
    end
  end
end
