Rails.application.routes.draw do
  root "releases#index"

  resources :releases do
    member do
      post :generate_notes
    end

    resources :pull_requests, only: [:new, :create, :edit, :update, :destroy]
  end

  resources :release_note_examples, only: [:index, :new, :create, :edit, :update, :destroy]
end