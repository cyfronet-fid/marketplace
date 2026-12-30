# frozen_string_literal: true

require "rails_helper"

RSpec.describe WebApi::ProblemSerializer do
  subject(:json) { JSON.parse(described_class.new(problem).serialize) }

  context "with a problem without detail and errors" do
    let(:problem) { WebApi::Problem.for(:forbidden) }

    it "has type, title and status only" do
      expect(json).to eq("type" => "/web_api/problems/forbidden", "title" => "Not permitted", "status" => 403)
    end
  end

  context "with a detail and field errors" do
    let(:problem) do
      WebApi::Problem.for(
        :malformed_request,
        detail: "The record has 1 field with errors.",
        errors: [WebApi::Problem::FieldError.new(pointer: "/public_contacts/1/email", code: "invalid_format",
                                                 detail: "Email is not valid.")]
      )
    end

    it "gives the detail and each error's JSON Pointer, code and detail" do
      expect(json).to include(
        "detail" => "The record has 1 field with errors.",
        "errors" => ["pointer" => "/public_contacts/1/email", "code" => "invalid_format",
                     "detail" => "Email is not valid."]
      )
    end
  end
end
