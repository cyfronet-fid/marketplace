# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Landing page", type: :request do
  context "when the request asks for HTML" do
    before { get landing_page_path }

    it "responds with success" do
      expect(response).to have_http_status(:ok)
    end

    it "renders in the clear layout" do
      expect(response).to render_template(layout: "layouts/clear")
    end
  end

  context "when the path has the json extension" do
    before { get landing_page_path(format: :json) }

    it "responds with not acceptable" do
      expect(response).to have_http_status(:not_acceptable)
    end
  end

  context "when the Accept header asks for JSON" do
    let(:headers) { { "Accept" => "application/json" } }

    before { get landing_page_path, headers: headers }

    it "responds with not acceptable" do
      expect(response).to have_http_status(:not_acceptable)
    end
  end
end
