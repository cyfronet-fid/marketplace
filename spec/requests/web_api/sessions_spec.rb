# frozen_string_literal: true

require "rails_helper"

RSpec.describe "WebApi session" do
  # The OmniAuth token verifier reads ActionController::Base.config, so a stub would not reach it.
  shared_context "with forgery protection on" do
    around do |example|
      protection = ActionController::Base.allow_forgery_protection
      ActionController::Base.allow_forgery_protection = true
      example.run
    ensure
      ActionController::Base.allow_forgery_protection = protection
    end
  end

  # config/routes.rb draws the auth mock in development only, so the routes are drawn again under the stubs.
  shared_context "with the auth mock on in development" do
    before do
      allow(Rails.env).to receive(:development?).and_return(true)
      allow(Mp::Application.config).to receive(:auth_mock).and_return(true)
      Rails.application.reload_routes!
    end

    after do
      allow(Rails.env).to receive(:development?).and_call_original
      allow(Mp::Application.config).to receive(:auth_mock).and_call_original
      Rails.application.reload_routes!
    end
  end

  let(:session_body) { response.parsed_body }

  describe "GET /web_api/session" do
    context "without a login" do
      before { get "/web_api/session" }

      it "answers 200 with the anonymous session of the contract" do
        expect(response).to have_http_status(:ok).and conform_to_the_contract
      end

      it "has no User" do
        expect(session_body).to include("authenticated" => false, "user" => nil)
      end

      it "sends the Check-in login path" do
        expect(session_body).to include("login_path" => "/users/auth/checkin")
      end

      it "sends the logout path" do
        expect(session_body).to include("logout_path" => "/web_api/session")
      end

      it "is never cached" do
        expect(response.headers["Cache-Control"]).to eq("no-store")
      end
    end

    # WebApi::BaseController skips the before-actions of the HTML pages.
    context "with a signed-in User" do
      let(:user) { create(:user, show_welcome_popup: true) }

      before do
        allow(Mp::Application.config).to receive(:credits)
          .and_return(Credits::Configuration.new("CREDITS_ENABLED" => "true"))
        allow(Category).to receive(:roots).and_call_original
        sign_in(user)
        get "/web_api/session"
      end

      it "keeps the welcome popup" do
        expect(user.reload.show_welcome_popup).to be(true)
      end

      it "grants no Credits" do
        expect(user.reload.credit_balance).to be_nil
      end

      it "loads no categories" do
        expect(Category).not_to have_received(:roots)
      end
    end

    context "when the Node sets its name and links" do
      before do
        allow(Mp::Application.config).to receive(:node).and_return(
          Node::Configuration.new(
            {
              "NODE_NAME" => "EOSC Test",
              "NODE_KNOWLEDGE_HUB_URL" => "https://example.org/knowledge-hub",
              "NODE_PRIVACY_POLICY_URL" => "https://example.org/privacy-policy"
            },
            variant: :marketplace
          )
        )
        get "/web_api/session"
      end

      it "sends the name" do
        expect(session_body).to include("node" => { "name" => "EOSC Test" })
      end

      it "sends the links" do
        expect(session_body["links"]).to eq(
          "knowledge_hub" => "https://example.org/knowledge-hub",
          "privacy_policy" => "https://example.org/privacy-policy"
        )
      end

      it "conforms to the contract" do
        expect(response).to conform_to_the_contract
      end
    end

    { marketplace: "EOSC Marketplace", pl: "EOSC PL", whitelabel: "White Label Marketplace" }.each do |variant, name|
      context "when a #{variant} Node sets neither its name nor its links" do
        before do
          allow(Mp::Application.config).to receive(:node).and_return(Node::Configuration.new({}, variant: variant))
          get "/web_api/session"
        end

        it "sends the name of the variant and no links" do
          expect(session_body).to include(
            "node" => { "name" => name },
            "links" => { "knowledge_hub" => nil, "privacy_policy" => nil }
          )
        end
      end
    end

    context "with the auth mock on in development" do
      include_context "with the auth mock on in development"

      before { get "/web_api/session" }

      it "sends the auth mock's login path" do
        expect(session_body).to include("login_path" => "/users/login")
      end

      it "signs the User in on a POST to the login path, as the frontend's form sends it" do
        post session_body["login_path"],
             params: { email: "anna@example.org", first_name: "Anna", last_name: "Example", password: "secret" }
        get projects_path

        expect(response).to have_http_status(:ok)
      end
    end

    context "with the auth mock on in development and forgery protection on" do
      include_context "with the auth mock on in development"
      include_context "with forgery protection on"

      before { get "/web_api/session" }

      it "signs the User in with the session's CSRF token as authenticity_token" do
        post session_body["login_path"],
             params: { email: "anna@example.org", first_name: "Anna", last_name: "Example",
                       authenticity_token: session_body["csrf_token"] }
        get projects_path

        expect(response).to have_http_status(:ok)
      end
    end

    context "with the auth mock on outside development" do
      before do
        allow(Mp::Application.config).to receive(:auth_mock).and_return(true)
        get "/web_api/session"
      end

      it "sends the Check-in login path" do
        expect(session_body).to include("login_path" => "/users/auth/checkin")
      end
    end

    # The frontend's login form POSTs to login_path with the token as authenticity_token.
    context "with forgery protection on" do
      include_context "with forgery protection on"

      before { get "/web_api/session" }

      it "gives a CSRF token that the Check-in login accepts" do
        post session_body["login_path"], params: { authenticity_token: session_body["csrf_token"] }

        expect(response).to redirect_to("/users/auth/checkin/callback")
      end

      # OmniAuth's test mode turns the refused token into a failed login, not an exception.
      it "refuses a login with another token" do
        post session_body["login_path"], params: { authenticity_token: "forged" }

        expect(response).not_to redirect_to("/users/auth/checkin/callback")
      end
    end
  end
end
