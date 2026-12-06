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

  def mapbox
    @list_of_venues = Venue.all.order({ :created_at => :desc })

    @points_for_map = []

    @list_of_venues.each do |a_venue|
      if a_venue.latitude.present? && a_venue.longitude.present?
        point = {
          :latitude => a_venue.latitude,
          :longitude => a_venue.longitude,
          :tooltip => "<a href='/venues/#{a_venue.id}'>#{ERB::Util.html_escape(a_venue.name)}</a><br>#{ERB::Util.html_escape(a_venue.address)}"
        }

        @points_for_map.push(point)
      end
    end

    render({ :template => "venue_templates/mapbox" })
  end

  def show
    the_id = params.fetch("path_id")

    matching_venues = Venue.where({ :id => the_id })

    @the_venue = matching_venues.at(0)

    @reviews_per_day = @the_venue.reviews.group_by_day(:created_at).count

    @points_for_map = []

    if @the_venue.latitude.present? && @the_venue.longitude.present?
      @points_for_map.push({ :latitude => @the_venue.latitude, :longitude => @the_venue.longitude, :tooltip => @the_venue.name })

      # Driving directions from the Art Institute, with the coordinates
      # coming from two records.
      @origin = Venue.find_by(name: "The Art Institute of Chicago")

      if @origin.present? && @origin.id != @the_venue.id && @origin.latitude.present?
        url = "https://api.mapbox.com/directions/v5/mapbox/driving/#{@origin.longitude},#{@origin.latitude};#{@the_venue.longitude},#{@the_venue.latitude}?steps=true&access_token=#{ENV.fetch("MAPBOX_ACCESS_TOKEN")}"

        raw_response = HTTP.get(url)
        parsed_data = JSON.parse(raw_response)

        route = parsed_data.fetch("routes", []).at(0)

        if route.present?
          @miles = (route.fetch("distance") / 1609.34).round(1)
          @minutes = (route.fetch("duration") / 60).round
          @steps = route.fetch("legs").at(0).fetch("steps").map { |step| step.fetch("maneuver").fetch("instruction") }
        end
      end
    end

    render({ :template => "venue_templates/show" })
  end

  def create
    the_venue = Venue.new
    the_venue.name = params.fetch("name_param")
    the_venue.address = params.fetch("address_param")
    the_venue.category = params.fetch("category_param")
    the_venue.description = params.fetch("description_param", "")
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
    the_venue.description = params.fetch("description_param", "")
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
