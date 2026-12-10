# frozen_string_literal: true

require "rails_helper"

RSpec.describe Credits::Configuration do
  subject(:configuration) { described_class.new(env) }

  context "without any setting" do
    let(:env) { {} }

    it { is_expected.not_to be_enabled }
    it { is_expected.to have_attributes(grant_amount: 1000, period_days: 90) }
  end

  context "with CREDITS_ENABLED=true" do
    let(:env) { { "CREDITS_ENABLED" => "true" } }

    it { is_expected.to be_enabled }
  end

  context "with CREDITS_ENABLED=false" do
    let(:env) { { "CREDITS_ENABLED" => "false" } }

    it { is_expected.not_to be_enabled }
  end

  context "with the amount and the period" do
    let(:env) { { "CREDITS_GRANT_AMOUNT" => " 250 ", "CREDITS_PERIOD_DAYS" => "30" } }

    it { is_expected.to have_attributes(grant_amount: 250, period_days: 30) }
  end

  context "with a grant amount of zero" do
    let(:env) { { "CREDITS_GRANT_AMOUNT" => "0" } }

    it { is_expected.to have_attributes(grant_amount: 0) }
  end

  context "with empty values" do
    let(:env) { { "CREDITS_GRANT_AMOUNT" => "", "CREDITS_PERIOD_DAYS" => "" } }

    it { is_expected.to have_attributes(grant_amount: 1000, period_days: 90) }
  end

  {
    "CREDITS_GRANT_AMOUNT" => %w[-5 12.5 many],
    "CREDITS_PERIOD_DAYS" => %w[0 -1 7.5 month]
  }.each do |name, values|
    values.each do |value|
      context "with #{name}=#{value}" do
        let(:env) { { name => value } }

        it "refuses to boot" do
          expect { configuration }.to raise_error(described_class::Error, /#{name}/)
        end
      end
    end
  end
end
