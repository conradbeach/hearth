import { Controller } from "@hotwired/stimulus"

const AN_HOUR = 60 * 60 * 1000

// An installed app reopens on the page it was left at, which may be yesterday's report. Coming back to it after a while
// starts from today's check-in instead.
export default class extends Controller {
  connect() {
    this.openedAt = Date.now()
  }

  refresh() {
    if (document.visibilityState === "visible" && Date.now() - this.openedAt > AN_HOUR) window.Turbo.visit("/")
  }
}
