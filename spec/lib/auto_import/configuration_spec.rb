# frozen_string_literal: true

require "rails_helper"

RSpec.describe AutoImport::Configuration do
  subject(:configuration) { described_class.new(env, variant: variant) }

  let(:variant) { "whitelabel" }

  context "without AUTO_IMPORT_ALL_ENABLED" do
    let(:env) { {} }

    it { is_expected.not_to be_enabled }
  end

  context "with AUTO_IMPORT_ALL_ENABLED=false" do
    let(:env) { { "AUTO_IMPORT_ALL_ENABLED" => "false" } }

    it { is_expected.not_to be_enabled }
  end

  context "with AUTO_IMPORT_ALL_ENABLED=true under whitelabel" do
    let(:env) { { "AUTO_IMPORT_ALL_ENABLED" => "true" } }

    it { is_expected.to be_enabled }
    it { is_expected.to have_attributes(cron: "*/3 * * * *", warning: nil) }
  end

  context "with AUTO_IMPORT_ALL_CRON" do
    let(:env) { { "AUTO_IMPORT_ALL_ENABLED" => "true", "AUTO_IMPORT_ALL_CRON" => "*/15 * * * *" } }

    it { is_expected.to have_attributes(cron: "*/15 * * * *") }
  end

  context "with a blank AUTO_IMPORT_ALL_CRON" do
    let(:env) { { "AUTO_IMPORT_ALL_ENABLED" => "true", "AUTO_IMPORT_ALL_CRON" => "" } }

    it { is_expected.to have_attributes(cron: "*/3 * * * *") }
  end

  %w[marketplace pl].each do |other_variant|
    context "with AUTO_IMPORT_ALL_ENABLED=true under #{other_variant}" do
      let(:env) { { "AUTO_IMPORT_ALL_ENABLED" => "true" } }
      let(:variant) { other_variant }

      it { is_expected.not_to be_enabled }

      it "warns that the setting has no effect" do
        expect(configuration.warning).to eq(
          "AUTO_IMPORT_ALL_ENABLED is true, but only the whitelabel variant imports on a schedule " \
          "(MARKETPLACE_VARIANT is #{other_variant.inspect}); the scheduled import is off"
        )
      end
    end

    context "with AUTO_IMPORT_ALL_ENABLED=false under #{other_variant}" do
      let(:env) { { "AUTO_IMPORT_ALL_ENABLED" => "false" } }
      let(:variant) { other_variant }

      it { is_expected.not_to be_enabled }
      it { is_expected.to have_attributes(warning: nil) }
    end
  end
end
