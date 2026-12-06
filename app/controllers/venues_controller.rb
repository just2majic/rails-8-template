class VenuesController < ApplicationController
  def index
    matching_venues = Venue.all

    @list_of_venues = matching_venues.order({ :created_at => :desc })

    render({ :template => "venue_templates/index" })
  end

  def show
    the_id = params.fetch("path_id")

    matching_venues = Venue.where({ :id => the_id })

    @the_venue = matching_venues.at(0)

    @reviews_per_day = @the_venue.reviews.group_by_day(:created_at).count

    render({ :template => "venue_templates/show" })
  end

  def create
    the_venue = Venue.new
    the_venue.name = params.fetch("name_param")
    the_venue.address = params.fetch("address_param")
    the_venue.category = params.fetch("category_param")
    the_venue.latitude = params.fetch("latitude_param")
    the_venue.longitude = params.fetch("longitude_param")

    if the_venue.valid?
      the_venue.save
      redirect_to("/venues", { :notice => "Venue created successfully." })
    else
      redirect_to("/venues", { :alert => the_venue.errors.full_messages.to_sentence })
    end
  end

  def update
    the_id = params.fetch("path_id")
    the_venue = Venue.where({ :id => the_id }).at(0)

    the_venue.name = params.fetch("name_param")
    the_venue.address = params.fetch("address_param")
    the_venue.category = params.fetch("category_param")
    the_venue.latitude = params.fetch("latitude_param")
    the_venue.longitude = params.fetch("longitude_param")

    if the_venue.valid?
      the_venue.save
      redirect_to("/venues/#{the_venue.id}", { :notice => "Venue updated successfully." } )
    else
      redirect_to("/venues/#{the_venue.id}", { :alert => the_venue.errors.full_messages.to_sentence })
    end
  end

  def destroy
    the_id = params.fetch("path_id")
    the_venue = Venue.where({ :id => the_id }).at(0)

    the_venue.destroy

    redirect_to("/venues", { :notice => "Venue deleted successfully." } )
  end
end
