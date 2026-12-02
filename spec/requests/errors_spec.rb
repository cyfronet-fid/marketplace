# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Error pages", type: :request do
  describe "the not found page" do
    context "when the request asks for HTML" do
      before { get "/404" }

      it "renders the page" do
        expect(response).to render_template("errors/not_found")
      end
    end

    context "when the Accept header asks for JSON" do
      let(:headers) { { "Accept" => "application/json" } }

      before { get "/404", headers: headers }

      it "responds with not found" do
        expect(response).to have_http_status(:not_found)
      end

      it "responds without a body" do
        expect(response.body).to be_empty
      end
    end

    context "when the Accept header asks for an image" do
      let(:headers) { { "Accept" => "image/png" } }

      before { get "/404", headers: headers }

      it "responds with not found" do
        expect(response).to have_http_status(:not_found)
      end

      it "responds without a body" do
        expect(response.body).to be_empty
      end
    end
  end

  describe "the unprocessable page" do
    context "when the request asks for HTML" do
      before { get "/422" }

      it "renders the page" do
        expect(response).to render_template("errors/unprocessable")
      end
    end

    context "when the Accept header asks for JSON" do
      let(:headers) { { "Accept" => "application/json" } }

      before { get "/422", headers: headers }

      it "responds with unprocessable content" do
        expect(response).to have_http_status(:unprocessable_content)
      end

      it "responds without a body" do
        expect(response.body).to be_empty
      end
    end
  end

  describe "the internal server error page" do
    context "when the request asks for HTML" do
      before { get "/500" }

      it "renders the page" do
        expect(response).to render_template("errors/internal_server_error")
      end
    end

    context "when the Accept header asks for JSON" do
      let(:headers) { { "Accept" => "application/json" } }

      before { get "/500", headers: headers }

      it "responds with internal server error" do
        expect(response).to have_http_status(:internal_server_error)
      end

      it "responds without a body" do
        expect(response.body).to be_empty
      end
    end

    context "when the Accept header asks for an image" do
      let(:headers) { { "Accept" => "image/png" } }

      before { get "/500", headers: headers }

      it "responds with internal server error" do
        expect(response).to have_http_status(:internal_server_error)
      end

      it "responds without a body" do
        expect(response.body).to be_empty
      end
    end
  end
end
