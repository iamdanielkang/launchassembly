Rails.application.routes.draw do
  draw(:hotwire_native)
  devise_for :users, path: "", path_names: {
    sign_in: "login",
    sign_out: "logout"
  }

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Landing pages
  root "pages#home"
  get "ai", to: "pages#ai"

  # Public lead form (kept at /leads for backward-compat — Meta forms, cached
  # landing pages — but creates a Contact and possibly a Company internally).
  resources :leads, only: [ :create ], controller: "public_contacts"
  get "leads/claim/:claim_token", to: "contact_claims#show", as: :claim_contact

  # Blog
  resources :blog, only: [ :index, :show ], controller: "blog"

  # Sitemap
  get "sitemap.xml", to: "sitemap#index", defaults: { format: :xml }, as: :sitemap

  # Super admin CRM
  namespace :super_admin do
    root "dashboard#index"

    get "dashboard", to: "dashboard#index", as: :dashboard
    patch "dashboard/contacts/:id", to: "dashboard#update_contact", as: :dashboard_update_contact
    patch "dashboard/companies/:id", to: "dashboard#update_company", as: :dashboard_update_company
    post "dashboard/companies", to: "dashboard#create_company", as: :dashboard_create_company
    post "dashboard/opportunities", to: "dashboard#create_opportunity", as: :dashboard_create_opportunity

    resource :xero_connection, only: [ :new, :destroy ] do
      get :callback
    end

    resources :blog_posts do
      collection do
        post :preview
      end
      member do
        post :publish
        post :unpublish
      end
    end

    resources :contacts do
      resources :opportunities, only: [ :new, :create ]
      member do
        get   :notes_panel
        patch :archive
        patch :unarchive
      end
    end

    # Notes attach to any combination of contact/company/opportunity.
    resources :notes, only: [ :create, :destroy ]

    resources :companies do
      resources :opportunities, only: [ :new, :create ]
      member do
        post :create_portal
      end
    end

    resources :opportunities, only: [ :index, :show, :new, :create, :edit, :update, :destroy ] do
      member do
        patch :update_stage
      end

      resources :proposals, only: [ :new, :create, :edit, :update, :show ] do
        member do
          post :share
          post :accept
          get  :download
        end
        collection do
          post :preview
        end
      end

      resources :invoices, only: [ :new, :create, :show, :destroy ] do
        member do
          post :finalize_invoice
          post :void_invoice
          post :resend_email
        end
      end

      resources :documents, only: [ :new, :create, :show, :edit, :update, :destroy ] do
        member do
          post :share
          post :void_document
          get  :download
        end
        collection do
          post :preview
        end
      end
    end
  end

  # Client portal
  namespace :portal do
    root "dashboard#index"
    resources :invoices, only: [ :index, :show ]
    resources :documents, only: [ :index, :show ] do
      member do
        get :sign
        patch :execute
        get :download
      end
    end
    resources :proposals, only: [ :index, :show ] do
      member do
        get :download
        post :accept
      end
    end
  end

  # Webhooks
  namespace :webhooks do
    get  "meta/leads", to: "meta_leads#verify"
    post "meta/leads", to: "meta_leads#create"
    post "xero", to: "xero#create"
  end
end
