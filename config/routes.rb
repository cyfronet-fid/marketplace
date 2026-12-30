# frozen_string_literal: true

Rails.application.routes.draw do
  pid_format_constraint = %r{[^/]+(?:/[^/]+)?}

  ############################## IMPORTANT!!! ################################
  # !!! Code of high security risk impact !!!
  # AAI service authentication is skipped for tests purpose
  # GET for a link, POST for the login form of the React app (GET /web_api/session gives the path).
  if Rails.env.development? && Mp::Application.config.auth_mock
    match "users/login" => "users/auth_mock#login", :via => %i[get post], :as => :users_login
  end

  #############################################################################

  devise_for :users, controllers: { omniauth_callbacks: "users/omniauth_callbacks" }, skip: [:sessions]
  as :user do
    delete "users/logout", to: "devise/sessions#destroy", as: :destroy_user_session
  end

  get "health_check", to: "rails/health#show", as: :rails_health_check
  get "service_autocomplete", to: "services#autocomplete", as: :service_autocomplete
  get "/robots.txt" => "home#robots"
  post "user_action", to: "user_action#create"
  if ActiveModel::Type::Boolean.new.cast(ENV.fetch("MP_ENABLE_EXTERNAL_SEARCH", false))
    get "/", to: "pages#landing_page", as: :new_landing_page
  end
  get "/datasources/:id", to: redirect("/services/%{id}")
  get "backoffice/datasources/:id", to: redirect("backoffice/services/%{id}")

  scope "/services" do
    get "/c/:category_id", to: "services#index", as: :category_services
  end
  resources :services, only: %i[index show], constraints: { id: pid_format_constraint } do
    scope module: :services do
      resources :offers, only: %i[index] do
        scope module: :offers do
          resources :notifications, only: %i[create destroy]
        end
      end
      resource :choose_offer, only: %i[show update]
      resource :configuration, only: %i[show update]
      resource :information, only: %i[show update]
      resource :summary, only: %i[show create]
      resource :cancel, only: :destroy
      resource :logo, only: :show
      resource :question, only: %i[new create]
      resources :opinions, only: :index
      resources :details, only: :index
      resources :guidelines, only: :index
      resources :bundles, only: :show
      resource :ordering_configuration, only: :show do
        scope module: :ordering_configuration do
          resources :offers, only: %i[index new edit create update destroy] do
            resource :publish, controller: "offers/publishes", only: :create
            resource :draft, controller: "offers/drafts", only: :create
            resource :summary, controller: "offers/summaries", only: %i[create update]
          end
          resources :bundles, only: %i[index new edit create update destroy] do
            resource :publish, controller: "bundles/publishes", only: :create
            resource :draft, controller: "bundles/drafts", only: :create
          end
        end
      end
    end
  end

  resource :comparisons, only: %i[show destroy] do
    scope module: :comparisons do
      resource :services, only: %i[create destroy]
    end
  end

  resources :categories, only: :show

  resources :catalogues, only: %i[index show] do
    scope module: :catalogues do
      resource :logo, only: :show
    end
  end

  if Mp::Variant.marketplace?
    resources :deployable_services, only: %i[index show] do
      scope module: :deployable_services do
        resource :logo, only: :show
      end
      # Reuse Services wizard controllers for ordering DeployableServices
      scope module: :services do
        resource :choose_offer, only: %i[show update]
        resource :information, only: %i[show update]
        resource :configuration, only: %i[show update]
        resource :summary, only: %i[show create]
      end
    end
  end

  resource :reports, only: %i[new create], constraints: ->(req) { req.format == :js }

  resources :projects do
    scope module: :projects do
      resource :add, only: :create
      resource :archive, only: :create
      resources :about, only: :index
      resources :research_products, only: %i[show index destroy]
      resources :services, only: %i[show index] do
        scope module: :services do
          resource :opinion, only: %i[new create]
          resource :conversation, only: %i[show create]
          resource :timeline, only: :show
          resource :infrastructure, only: :destroy if Mp::Variant.marketplace?
        end
      end
      resource :conversation, only: %i[show create]
    end
  end

  resource :profile, only: %i[show edit update destroy]
  # Read at each request, so switching Credits off takes the page away (404).
  constraints(->(_) { Mp::Application.config.credits.enabled? }) { resource :credits, only: :show }

  resources :providers, only: %i[index show], constraints: { id: pid_format_constraint } do
    scope module: :providers do
      resource :question, only: %i[new create]
      resources :details, only: :index
      resource :logo, only: :show
    end
  end

  resources :research_products, only: %i[new create]

  resources :favourites, only: :index
  post "favourites/services", to: "favourites/services#update"

  resource :help, only: :show, path: "user_documentation"

  resource :backoffice, only: :show
  namespace :backoffice do
    scope "/services" do
      get "/c/:category_id", to: "services#index", as: :category_services
    end
    namespace :statuses do
      resources :providers, only: %i[create]
      resources :catalogues, only: %i[create]
    end
    resources :services, controller: "services", constraints: { id: pid_format_constraint } do
      scope module: :services do
        resource :logo_preview, only: :show
        resources :offers do
          resource :publish, controller: "offers/publishes", only: :create
          resource :draft, controller: "offers/drafts", only: :create
          resource :summary, controller: "offers/summaries", only: %i[create update]
          # pl's and whitelabel's offer form exits through it.
          post :exit unless Mp::Variant.marketplace?
        end
        resources :bundles do
          resource :publish, controller: "bundles/publishes", only: :create
          resource :draft, controller: "bundles/drafts", only: :create
        end
        resource :publish, only: :create
        resource :draft, only: :create
        resource :unpublish, only: :create if Mp::Variant.whitelabel?
      end
    end
    get "service_autocomplete", to: "services#autocomplete", as: :service_autocomplete
    resources :approval_requests, only: %i[index show edit update]
    resources :providers, constraints: { id: pid_format_constraint } do
      resource :publish, controller: "providers/publishes", only: :create
      resource :unpublish, controller: "providers/unpublishes", only: :create
      resource :wizard, controller: "providers/steps", only: %i[show update]
      post :exit
    end
    resources :catalogues do
      resource :publish, controller: "catalogues/publishes", only: :create
      resource :unpublish, controller: "catalogues/unpublishes", only: :create
    end
    resources :statistics, only: :index
    # Read at each request, so switching Credits off takes the pages away (404).
    constraints(->(_) { Mp::Application.config.credits.enabled? }) do
      resources :credits, only: :index
      resources :users, only: [] do
        resource :credits, controller: "users/credits", only: %i[show update]
      end
    end
    get "other_settings", to: "other_settings/scientific_domains#index", as: :scientific_domains
    namespace :other_settings do
      resources :scientific_domains
      resources :categories
      resources :platforms
      get "vocabularies", to: "vocabularies#index", type: "access_type", as: :vocabularies
      scope "/vocabularies" do
        VOCABULARY_TYPES.each do |type, opts|
          resources opts[:route], controller: "vocabularies", type: type.to_s
        end
      end
    end
  end

  post "/backoffice/services/:service_id/offers/:offer_id/duplicate", to: "backoffice/services/offers#duplicate",
                                                                      as: :duplicate_offer

  post "/backoffice/services/:service_id/offers/fetch_subtypes", to: "backoffice/services/offers#fetch_subtypes"

  resource :executive, only: :show
  namespace :executive do
    resources :statistics, only: :index
  end

  mount Rswag::Ui::Engine => "/api_docs/swagger"
  mount Rswag::Api::Engine => "/api_docs/swagger"

  namespace :api do
    get "/services" => "services#index", :defaults => { format: :json }, :as => :services_api
    namespace :webhooks do
      post "/jira" => "jiras#create", :as => :jira
    end

    namespace :v1 do
      namespace :search do
        resources :services, only: [:index]
      end

      if Mp::Variant.pl?
        namespace :catalogue do
          resources :services, only: %i[index]
        end
      end

      resources :resources, only: %i[index show], constraints: { id: pid_format_constraint } do
        resources :offers, only: %i[index create show destroy update], module: :resources
      end
      resources :oms, controller: :omses, only: %i[index show update] do
        resources :events, only: :index, module: :omses
        resources :messages, only: %i[index show create update], module: :omses
        resources :projects, only: %i[index show update], module: :omses do
          resources :project_items, only: %i[index show update], module: :projects
        end
      end
      namespace :ess do
        resources :services, only: %i[index show], constraints: { id: pid_format_constraint }
        resources :datasources, only: %i[index show], constraints: { id: pid_format_constraint }
        resources :providers, only: %i[index show]
        resources :catalogues, only: %i[index show]
        resources :offers, only: %i[index show]
        resources :bundles, only: %i[index show]
        if Mp::Variant.marketplace?
          resources :deployable_services, only: %i[index show], constraints: { id: pid_format_constraint }
        end
      end
      # JSON by default, so a request without a valid token gets Devise's 401,
      # not a redirect to the sign-in page, whatever its Accept header.
      namespace :statistics, defaults: { format: :json } do
        resources :services, only: %i[index show], constraints: { id: pid_format_constraint }
      end
      resources :users, only: :show, constraints: { id: pid_format_constraint }
    end
  end

  resource :api_docs, only: %i[show create]

  # The JSON API of the React backoffice (ADR-0013), in every variant.
  namespace :web_api do
    resource :session, only: :show

    # Keep last in the scope: every other /web_api path answers the not_found problem.
    match "(*path)", to: "unknown_paths#show", via: :all, format: false
  end

  resource :admin, only: :show
  namespace :admin do
    resources :jobs, only: :index
    resource :help, only: :show
    resources :help_sections, except: %i[index show]
    resources :help_items, except: %i[index show]
    resource :features, only: [:show]
    resources :tour_feedbacks, except: %i[update destroy]
    post "features/enable_modal"
    post "features/disable_modal"
    resources :lead_sections, except: :show
    resources :leads, except: :show
  end

  # Sidekiq monitoring and split dashboard
  authenticate :user, lambda(&:admin?) do
    require "sidekiq/web"
    require "sidekiq/cron/web"
    mount Sidekiq::Web => "/admin/sidekiq"
  end

  resource :tour_histories, only: :create
  resource :tour_feedbacks, only: :create

  direct :overview_tour_first_service do |params|
    service = Service.where(status: %i[published unverified errored]).order(:name).first
    service_path(service, params)
  end

  get "errors/not_found"
  get "errors/unprocessable"
  get "errors/internal_server_error"
  get "about", to: "pages#about", as: :about
  get "target_users", to: "pages#target_users", as: :target_users
  get "communities", to: "pages#communities", as: :communities
  get "about_projects", to: "pages#about_projects", as: :about_projects
  get "landing_page", to: "pages#landing_page", as: :landing_page

  namespace :federation do
    resources :services, only: [:index]
  end

  if Rails.env.development?
    get "designsystem" => "designsystem#index"
    get "designsystem/:file" => "designsystem#show", :constraints => { file: %r{[^/.]+} }
  end

  match "/404", to: "errors#not_found", via: :all
  match "/422", to: "errors#unprocessable", via: :all
  match "/500", to: "errors#internal_server_error", via: :all

  root "home#index"
end
