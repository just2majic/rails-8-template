import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    markers: Array,
    zoom: { type: Number, default: 11 },
  }

  async connect() {
    const { Map } = await google.maps.importLibrary("maps")
    const { AdvancedMarkerElement } = await google.maps.importLibrary("marker")

    const map = new Map(this.element, {
      center: { lat: 41.8781, lng: -87.6298 },
      zoom: this.zoomValue,
      mapId: "DEMO_MAP_ID",
    })

    const infoWindow = new google.maps.InfoWindow()
    const bounds = new google.maps.LatLngBounds()

    this.markersValue.forEach((point) => {
      const position = { lat: point.lat, lng: point.lng }
      bounds.extend(position)

      const marker = new AdvancedMarkerElement({
        map: map,
        position: position,
        title: point.title,
      })

      marker.addListener("click", () => {
        infoWindow.setContent(point.tooltip)
        infoWindow.open({ map: map, anchor: marker })
      })
    })

    if (this.markersValue.length > 1) {
      map.fitBounds(bounds)
    } else if (this.markersValue.length == 1) {
      map.setCenter({ lat: this.markersValue[0].lat, lng: this.markersValue[0].lng })
    }
  }
}
