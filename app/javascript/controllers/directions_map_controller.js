import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    mapboxgl.accessToken = document.head.querySelector("meta[name=mapbox_access_token]").content

    const map = new mapboxgl.Map({
      container: "directions_map",
      style: "mapbox://styles/mapbox/streets-v12",
      center: [-87.6298, 41.8781],
      zoom: 9
    })

    map.addControl(
      new MapboxDirections({ accessToken: mapboxgl.accessToken }),
      "top-left"
    )
  }
}
