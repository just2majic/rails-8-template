import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  async connect() {
    const { Map } = await google.maps.importLibrary("maps")
    const { AdvancedMarkerElement } = await google.maps.importLibrary("marker")
    const { PlaceAutocompleteElement } = await google.maps.importLibrary("places")

    // The minimap, centered on Chicago.
    const map = new Map(document.getElementById("minimap"), {
      center: { lat: 41.8781, lng: -87.6298 },
      zoom: 10,
      mapId: "DEMO_MAP_ID",
    })

    // A pin with no position yet. It appears when a place is picked.
    const marker = new AdvancedMarkerElement({ map: map })

    // The search box, with a border (our stylesheet removes the one it
    // comes with), placed in its container.
    const searchBox = new PlaceAutocompleteElement()
    searchBox.style.border = "1px solid #ccc"
    searchBox.style.borderRadius = "8px"
    searchBox.style.marginBottom = "8px"
    document.getElementById("search_box_container").appendChild(searchBox)

    // When the user picks a result, fetch its details, move the map,
    // and copy the details into the form.
    searchBox.addEventListener("gmp-select", async (event) => {
      const place = event.placePrediction.toPlace()
      await place.fetchFields({ fields: ["displayName", "formattedAddress", "location", "viewport"] })

      if (place.viewport) {
        map.fitBounds(place.viewport)
      } else {
        map.setCenter(place.location)
        map.setZoom(16)
      }
      marker.position = place.location

      document.getElementById("name_field").value = place.displayName
      document.getElementById("address_field").value = place.formattedAddress
      document.getElementById("latitude_field").value = place.location.lat()
      document.getElementById("longitude_field").value = place.location.lng()
    })
  }
}
