# frozen_string_literal: true

require "rails_helper"

RSpec.describe Tasks::ImportAllJob, type: :job do
  let(:import_all_task) { instance_double(Rake::Task, invoke: true) }

  before do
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

  describe "the cron entry" do
    let(:entry) do
      YAML.safe_load(ERB.new(Rails.root.join("config/schedule.yml").read).result)["tasks_auto_import_all"]
    end

    before { allow(ENV).to receive(:fetch).and_call_original }

    it "is disabled by default" do
      expect(entry["status"]).to eq("disabled")
    end

    it "runs every 3 minutes by default" do
      expect(entry["cron"]).to eq("*/3 * * * *")
    end

    it "runs Tasks::ImportAllJob on the imports queue" do
      expect(entry.slice("class", "queue")).to eq("class" => "Tasks::ImportAllJob", "queue" => "imports")
    end

    it "is enabled when AUTO_IMPORT_ALL_ENABLED is true" do
      allow(ENV).to receive(:fetch).with("AUTO_IMPORT_ALL_ENABLED", "false").and_return("true")

      expect(entry["status"]).to eq("enabled")
    end

    it "stays disabled for any other value of AUTO_IMPORT_ALL_ENABLED" do
      allow(ENV).to receive(:fetch).with("AUTO_IMPORT_ALL_ENABLED", "false").and_return("1")

      expect(entry["status"]).to eq("disabled")
    end

    it "reads the schedule from AUTO_IMPORT_ALL_CRON" do
      allow(ENV).to receive(:fetch).with("AUTO_IMPORT_ALL_CRON", "*/3 * * * *").and_return("*/15 * * * *")

      expect(entry["cron"]).to eq("*/15 * * * *")
    end
  end
end
