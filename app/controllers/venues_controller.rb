class VenuesController < ApplicationController
  def index
    matching_venues = Venue.all

    @list_of_venues = matching_venues.order({ :created_at => :desc })

    @markers = []

    @list_of_venues.each do |a_venue|
      if a_venue.latitude.present? && a_venue.longitude.present?
        marker = {
          :lat => a_venue.latitude,
          :lng => a_venue.longitude,
          :title => a_venue.name,
          :tooltip => "<a href='/venues/#{a_venue.id}'>#{ERB::Util.html_escape(a_venue.name)}</a><br>#{ERB::Util.html_escape(a_venue.address)}"
        }

        @markers.push(marker)
      end
    end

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

    # The place search panel fills in the coordinates. If the user typed an
    # address without picking a search result, look the coordinates up.
    if the_venue.latitude.blank? && the_venue.address.present?
      url = "https://maps.googleapis.com/maps/api/geocode/json?address=#{CGI.escape(the_venue.address)}&key=#{ENV.fetch("GOOGLE_MAPS_API_KEY")}"

      raw_response = HTTP.get(url)
      parsed_data = JSON.parse(raw_response)

      first_match = parsed_data.fetch("results").at(0)

      if first_match.present?
        location = first_match.fetch("geometry").fetch("location")

        the_venue.latitude = location.fetch("lat")
        the_venue.longitude = location.fetch("lng")
      end
    end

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
