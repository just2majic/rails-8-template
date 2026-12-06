Rails.application.routes.draw do
  root({ :controller => "venues", :action => "index" })

  # Routes for the Review resource:

  # CREATE
  post("/insert_review", { :controller => "reviews", :action => "create" })

  # READ
  get("/reviews", { :controller => "reviews", :action => "index" })

  get("/export_reviews", { :controller => "reviews", :action => "export" })

  get("/reviews/:path_id", { :controller => "reviews", :action => "show" })

  # UPDATE

  post("/modify_review/:path_id", { :controller => "reviews", :action => "update" })

  # DELETE
  get("/delete_review/:path_id", { :controller => "reviews", :action => "destroy" })

  #------------------------------

  # Routes for the Venue resource:

  # CREATE
  post("/insert_venue", { :controller => "venues", :action => "create" })

  # READ
  get("/venues", { :controller => "venues", :action => "index" })

  get("/venues_mapbox", { :controller => "venues", :action => "mapbox" })

  get("/venues/:path_id", { :controller => "venues", :action => "show" })

  # UPDATE

  post("/modify_venue/:path_id", { :controller => "venues", :action => "update" })

  # DELETE
  get("/delete_venue/:path_id", { :controller => "venues", :action => "destroy" })

  #------------------------------

  devise_for :users

  get("/stats", { :controller => "stats", :action => "index" })
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Render's health check (healthCheckPath in render.yaml) and the Docker HEALTHCHECK use it.
  get "up" => "rails/health#show", as: :rails_health_check

  # This is a blank app! Pick your first screen, build out the RCAV, and go from there. E.g.:
  # get("/your_first_screen", { :controller => "pages", :action => "first" })
end
