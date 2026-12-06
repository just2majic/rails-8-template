import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    mapboxgl.accessToken = document.head.querySelector("meta[name=mapbox_access_token]").content

    // The minimap, centered on Chicago.
    const map = new mapboxgl.Map({
      container: "minimap",
      style: "mapbox://styles/mapbox/streets-v12",
      center: [-87.6298, 41.8781],
      zoom: 9
    })

    // The search box, connected to the minimap so that
    // picking a result moves the map and drops a pin.
    const searchBox = new mapboxsearch.MapboxSearchBox()
    searchBox.accessToken = mapboxgl.accessToken
    searchBox.options = { country: "us", language: "en", limit: 10 }
    searchBox.mapboxgl = mapboxgl
    searchBox.marker = true
    searchBox.bindMap(map)

    document.getElementById("search_box_container").appendChild(searchBox)

    // When the user picks a result, copy its details into the form.
    searchBox.addEventListener("retrieve", (event) => {
      const feature = event.detail.features[0]

      document.getElementById("name_field").value = feature.properties.name
      document.getElementById("address_field").value = feature.properties.full_address
      document.getElementById("longitude_field").value = feature.geometry.coordinates[0]
      document.getElementById("latitude_field").value = feature.geometry.coordinates[1]
    })
  }
}
