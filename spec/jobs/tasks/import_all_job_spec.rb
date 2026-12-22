# frozen_string_literal: true

require "rails_helper"

RSpec.describe Tasks::ImportAllJob, type: :job do
  let(:import_all_task) { instance_double(Rake::Task, invoke: true) }
  let(:auto_import_env) { { "AUTO_IMPORT_ALL_ENABLED" => "true" } }
  let(:schedule) { YAML.safe_load(ERB.new(Rails.root.join("config/schedule.yml").read).result) }

  before do
    allow(Mp::Application.config).to receive(:auto_import).and_return(
      AutoImport::Configuration.new(auto_import_env, variant: "whitelabel")
    )
    allow(Rake::Task).to receive(:clear)
    allow(Rails.application).to receive(:load_tasks)
    allow(Rake::Task).to receive(:[]).with("import:all").and_return(import_all_task)
  end

  it "runs on the imports queue" do
    expect(described_class.new.queue_name).to eq("imports")
  end

  context "when performed" do
    before { described_class.perform_now }

    it "clears the rake task registry before loading tasks, so every run in the worker imports", :aggregate_failures do
      expect(Rake::Task).to have_received(:clear).ordered
      expect(Rails.application).to have_received(:load_tasks).ordered
    end

    it "invokes the import:all rake task" do
      expect(import_all_task).to have_received(:invoke)
    end
  end

  context "when import:authorize stores a token in the process" do
    before do
      allow(import_all_task).to receive(:invoke) { ENV["MP_IMPORT_TOKEN"] = "token of this run" }
    end

    around do |example|
      original = ENV.fetch("MP_IMPORT_TOKEN", nil)
      ENV.delete("MP_IMPORT_TOKEN")
      example.run
    ensure
      ENV["MP_IMPORT_TOKEN"] = original
    end

    it "drops the token after the run, so the next run fetches a fresh one" do
      described_class.perform_now

      expect(ENV.fetch("MP_IMPORT_TOKEN", nil)).to be_nil
    end
  end

  context "when a configured MP_IMPORT_TOKEN is set" do
    before do
      allow(import_all_task).to receive(:invoke) { ENV["MP_IMPORT_TOKEN"] = "token of this run" }
    end

    around do |example|
      original = ENV.fetch("MP_IMPORT_TOKEN", nil)
      ENV["MP_IMPORT_TOKEN"] = "configured token"
      example.run
    ensure
      ENV["MP_IMPORT_TOKEN"] = original
    end

    it "keeps the configured token" do
      described_class.perform_now

      expect(ENV.fetch("MP_IMPORT_TOKEN", nil)).to eq("configured token")
    end
  end

  describe "enqueueing" do
    let(:imports_queue) { instance_double(Sidekiq::Queue, size: waiting) }

    around do |example|
      adapter = ActiveJob::Base.queue_adapter
      ActiveJob::Base.queue_adapter = :test
      example.run
    ensure
      ActiveJob::Base.queue_adapter = adapter
    end

    before { allow(Sidekiq::Queue).to receive(:new).with("imports").and_return(imports_queue) }

    context "with no run waiting in the imports queue" do
      let(:waiting) { 0 }

      it "enqueues the run" do
        expect { described_class.perform_later }.to have_enqueued_job(described_class).on_queue("imports")
      end
    end

    context "with a run already waiting in the imports queue" do
      let(:waiting) { 1 }

      it "skips the run, so a slow import does not pile up a backlog" do
        expect { described_class.perform_later }.not_to have_enqueued_job(described_class)
      end
    end
  end

  describe "the cron entry" do
    let(:entry) { schedule["tasks_auto_import_all"] }

    it "runs every 3 minutes by default" do
      expect(entry["cron"]).to eq("*/3 * * * *")
    end

    it "runs Tasks::ImportAllJob on the imports queue" do
      expect(entry.slice("class", "queue")).to eq("class" => "Tasks::ImportAllJob", "queue" => "imports")
    end

    context "with AUTO_IMPORT_ALL_CRON" do
      let(:auto_import_env) { { "AUTO_IMPORT_ALL_ENABLED" => "true", "AUTO_IMPORT_ALL_CRON" => "*/15 * * * *" } }

      it "runs on that schedule" do
        expect(entry["cron"]).to eq("*/15 * * * *")
      end
    end
  end

  # There is no cron entry then, but a retry or a manual run still starts the job.
  context "with the scheduled import off" do
    let(:auto_import_env) { { "AUTO_IMPORT_ALL_ENABLED" => "false" } }

    it "has no cron entry, so sidekiq-cron deletes the one of a previous boot" do
      expect(schedule).not_to have_key("tasks_auto_import_all")
    end

    it "doesn't import" do
      described_class.perform_now

      expect(Rake::Task).not_to have_received(:[])
    end

    context "with a configured MP_IMPORT_TOKEN" do
      around do |example|
        original = ENV.fetch("MP_IMPORT_TOKEN", nil)
        ENV["MP_IMPORT_TOKEN"] = "configured token"
        example.run
      ensure
        ENV["MP_IMPORT_TOKEN"] = original
      end

      it "keeps the token" do
        described_class.perform_now

        expect(ENV.fetch("MP_IMPORT_TOKEN", nil)).to eq("configured token")
      end
    end
  end
end
