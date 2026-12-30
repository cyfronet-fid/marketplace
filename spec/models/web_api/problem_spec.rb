# frozen_string_literal: true

require "rails_helper"

RSpec.describe WebApi::Problem do
  let(:contract) { YAML.load_file(Rails.root.join("spec/contracts/backoffice.openapi.yaml")) }
  let(:contract_types) { contract.dig("components", "schemas", "Problem", "properties", "type", "enum") }

  # The error table of the contract: the examples of the Problem schema, by type.
  let(:contract_problems) do
    contract.dig("components", "examples").values.filter_map do |example|
      value = example["value"]
      [value["type"], value.slice("title", "status")] if value.is_a?(Hash) && contract_types.include?(value["type"])
    end.to_h
  end

  # Types the resource endpoints bring with them.
  let(:not_yet_raised) do
    %w[
      /web_api/problems/invalid_status_change
      /web_api/problems/validation_failed
      /web_api/problems/missing_required_fields
    ]
  end

  described_class::REGISTRY.each_key do |key|
    it "gives #{key} the type, title and status of the contract" do
      problem = described_class.for(key)

      expect(contract_problems[problem.type]).to eq("title" => problem.title, "status" => problem.status)
    end
  end

  it "has every type of the contract except those of the resource endpoints" do
    types = described_class::REGISTRY.keys.map { |key| described_class.for(key).type }

    expect(types).to match_array(contract_types - not_yet_raised)
  end

  it "refuses a key that is not in the registry" do
    expect { described_class.for(:teapot) }.to raise_error(ArgumentError, /teapot/)
  end
end
