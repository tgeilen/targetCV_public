Rails.application.routes.draw do
  # Devise routes for password reset only (confirmations handled separately)
  devise_for :users, skip: [:sessions, :registrations, :confirmations], controllers: {
    passwords: 'api/passwords'
  }

  # API routes for frontend components
  namespace :api do
    # Manual confirmation routes - API endpoint separate from frontend route
    get 'users/confirmations', to: 'confirmations#show'
    post 'users/confirmations', to: 'confirmations#create'
    
    resources :users, only: [:create] do
      collection do
        post :signin
        delete :signout
        get :current
        patch :update_profile
        get :dashboard
        get :master_data_for_cv
        post :resend_confirmation
      end
    end

    resources :cvs do
      member do
        post :save_draft
        get :load_draft
        post :duplicate
        post :increment_export
      end
      collection do
        post :create_from_master
        post :create_from_upload
      end
      
      # CV References - new endpoints for frontend PDF combination
      resources :references, controller: 'cv_references', only: [:index] do
        collection do
          get :pdf     # GET /api/cvs/:cv_id/references/pdf
          get :info    # GET /api/cvs/:cv_id/references/info
        end
      end
      
      resources :personal_info, controller: 'cv_personal_infos'
      resources :education_entries, controller: 'cv_education_entries' do
        resources :reference_documents, except: [:new, :edit] do
          member do
            get :download
          end
          collection do
            post :reorder
          end
        end
      end
      resources :experience_entries, controller: 'cv_experience_entries' do
        resources :reference_documents, except: [:new, :edit] do
          member do
            get :download
          end
          collection do
            post :reorder
          end
        end
      end
      resources :activity_entries, controller: 'cv_activity_entries' do
        resources :reference_documents, except: [:new, :edit] do
          member do
            get :download
          end
          collection do
            post :reorder
          end
        end
      end
      resources :skill_category_entries, controller: 'cv_skill_category_entries' do
        collection do
          patch :reorder
        end
        member do
          post :from_master, to: 'cv_skill_category_entries#create_from_master'
        end
      end
      resources :exports, controller: 'cv_exports' do
        member do
          get :download
          get :download_with_references
        end
      end
    end

    # Master data endpoints with reference documents
    resources :master_skill_categories
    
    resources :master_experience_entries, except: [:new, :edit] do
      resources :reference_documents, except: [:new, :edit] do
        member do
          get :download
        end
        collection do
          post :reorder
        end
      end
    end
    
    resources :master_education_entries, except: [:new, :edit] do
      resources :reference_documents, except: [:new, :edit] do
        member do
          get :download
        end
        collection do
          post :reorder
        end
      end
    end
    
    resources :master_activities, except: [:new, :edit] do
      resources :reference_documents, except: [:new, :edit] do
        member do
          get :download
        end
        collection do
          post :reorder
        end
      end
    end

    # Master data routes for CV creation wizard
    namespace :master_data do
      get :all
    end

    # CV Parser routes for OCR and LLM extraction
    namespace :cv_parser do
      post :upload, to: 'cv_parser#upload'
    end
  end
  
  # Legacy API routes for frontend compatibility (will be migrated to /api namespace)
  post '/auth/signup', to: 'api/users#create'
  post '/auth/signin', to: 'api/users#signin'
  delete '/auth/signout', to: 'api/users#signout'
  get '/auth/current', to: 'api/users#current'
  
  # Legacy CV routes (will be migrated to API) - keeping database operations, removing preview generation
  post "cv/save_draft", to: "cv#save_draft"
  get "cv/load_draft", to: "cv#load_draft"
  post "cv/download", to: "cv#download"
  
  # Enhanced CV Creator routes with optional parameters
  get '/cv-creator(/:cv_id)', to: 'cv#create', constraints: { cv_id: /\d+/ }, as: 'cv_creator'
  
  # Marketing-friendly redirects
  get '/create-cv', to: redirect('/cv-creator')
  get '/build-resume', to: redirect('/cv-creator')
  get '/make-cv', to: redirect('/cv-creator')
  get '/cv-builder', to: redirect('/cv-creator')
  get '/resume-builder', to: redirect('/cv-creator')
  get '/quick-cv', to: redirect('/cv-creator?sample=true')
  get '/cv-wizard', to: redirect('/cv-creator?wizard=true')
  get '/try-sample', to: redirect('/cv-creator?sample=true')
  get '/cv-demo', to: redirect('/cv-creator?sample=true')
  
  # Master Data Management Routes
  namespace :master_data do
    resources :experiences, only: [:index, :create, :update, :destroy]
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # SPA catch-all route - must be last
  get '*path', to: 'application#spa', constraints: ->(request) {
    !request.xhr? && request.format.html? && !request.path.start_with?('/api/')
  }
  
  # Root route
  root 'application#spa'
end
