# frozen_string_literal: true

require "rails_helper"

# The base controller has no endpoint of its own that requires a login, so an
# anonymous subclass stands in for the resource controllers.
RSpec.describe WebApi::BaseController, type: :controller do
  controller(described_class) do
    def index
      authorize :backoffice, :show?
      policy_scope(Service)
      head :ok
    end

    def without_authorize
      head :ok
    end

    def show
      authorize :backoffice, :show?
      Service.find(params[:id])
      head :ok
    end

    def create
      authorize :backoffice, :show?
      head :created
    end

    def update
      authorize :backoffice, :show?
      params.require(:service)
      head :ok
    end

    def destroy
      authorize :backoffice, :show?
      raise "unexpected"
    end
  end

  let(:coordinator) { create(:user, roles: [:coordinator]) }

  before do
    routes.draw do
      get "index" => "web_api/base#index"
      get "without_authorize" => "web_api/base#without_authorize"
      get "show/:id" => "web_api/base#show"
      post "create" => "web_api/base#create"
      patch "update" => "web_api/base#update"
      delete "destroy" => "web_api/base#destroy"
    end
  end

  context "without a session" do
    before { get :index }

    it_behaves_like "a web_api problem", "unauthenticated", "No session", 401
  end

  context "with a User the backoffice policy refuses" do
    before do
      sign_in(create(:user))
      get :index
    end

    it_behaves_like "a web_api problem", "forbidden", "Not permitted", 403
  end

  context "with a User the backoffice policy permits" do
    before do
      sign_in(coordinator)
      get :index
    end

    it "runs the action" do
      expect(response).to have_http_status(:ok)
    end
  end

  context "with a record that does not exist" do
    before do
      sign_in(coordinator)
      get :show, params: { id: 0 }
    end

    it_behaves_like "a web_api problem", "not_found", "No record", 404
  end

  context "with a body that is not valid JSON" do
    before do
      sign_in(coordinator)
      request.headers["Content-Type"] = "application/json"
      patch :update, body: '{"service": '
    end

    it_behaves_like "a web_api problem", "malformed_request", "The request is not correct", 400
  end

  context "without a required parameter" do
    before do
      sign_in(coordinator)
      patch :update, params: { other: "value" }, as: :json
    end

    it_behaves_like "a web_api problem", "malformed_request", "The request is not correct", 400
  end

  describe "an unhandled exception" do
    before { sign_in(coordinator) }

    context "when the environment is production" do
      before do
        allow(Rails).to receive(:env).and_return(ActiveSupport::EnvironmentInquirer.new("production"))
        allow(Sentry).to receive(:capture_exception)
        delete :destroy
      end

      it_behaves_like "a web_api problem", "internal_error", "Error in the server", 500

      it "is reported to Sentry" do
        expect(Sentry).to have_received(:capture_exception).with(an_instance_of(RuntimeError))
      end

      it "does not give the exception's message" do
        expect(response.body).not_to include("unexpected")
      end
    end

    # verify_authorized runs after the action has rendered its answer.
    context "when the environment is production and an action never calls authorize" do
      before do
        allow(Rails).to receive(:env).and_return(ActiveSupport::EnvironmentInquirer.new("production"))
        allow(Sentry).to receive(:capture_exception)
        get :without_authorize
      end

      it_behaves_like "a web_api problem", "internal_error", "Error in the server", 500

      it "is reported to Sentry" do
        expect(Sentry).to have_received(:capture_exception).with(an_instance_of(Pundit::AuthorizationNotPerformedError))
      end
    end

    it "re-raises in test" do
      expect { delete :destroy }.to raise_error(RuntimeError, "unexpected")
    end

    it "re-raises in development" do
      allow(Rails).to receive(:env).and_return(ActiveSupport::EnvironmentInquirer.new("development"))

      expect { delete :destroy }.to raise_error(RuntimeError, "unexpected")
    end
  end

  describe "the CSRF check" do
    include_context "with forgery protection on"

    context "with a session and no X-CSRF-Token" do
      before do
        sign_in(coordinator)
        post :create
      end

      it_behaves_like "a web_api problem", "invalid_csrf_token", "The CSRF token is not valid", 422
    end

    context "with a session and a wrong X-CSRF-Token" do
      before do
        sign_in(coordinator)
        request.headers["X-CSRF-Token"] = "wrong"
        post :create
      end

      it_behaves_like "a web_api problem", "invalid_csrf_token", "The CSRF token is not valid", 422
    end

    # An expired session on a save: 422 first, then 401 after the frontend
    # reloads the session and retries with the new token.
    context "without a session and without a valid X-CSRF-Token" do
      before { post :create }

      it_behaves_like "a web_api problem", "invalid_csrf_token", "The CSRF token is not valid", 422
    end

    # The session store holds the token; the unmasked token is valid in the header.
    context "with a session and the session's X-CSRF-Token" do
      before do
        sign_in(coordinator)
        token = SecureRandom.urlsafe_base64(ActionController::RequestForgeryProtection::AUTHENTICITY_TOKEN_LENGTH)
        session[:_csrf_token] = token
        request.headers["X-CSRF-Token"] = token
        post :create
      end

      it "runs the action" do
        expect(response).to have_http_status(:created)
      end
    end
  end

  describe "fail-closed authorization" do
    before { sign_in(coordinator) }

    it "fails an action that never calls authorize" do
      expect { get :without_authorize }.to raise_error(Pundit::AuthorizationNotPerformedError)
    end
  end

  describe "an index action that never calls policy_scope" do
    controller(described_class) do
      def index
        authorize :backoffice, :show?
        head :ok
      end
    end

    before { sign_in(coordinator) }

    it "fails" do
      expect { get :index }.to raise_error(Pundit::PolicyScopingNotPerformedError)
    end
  end
end
