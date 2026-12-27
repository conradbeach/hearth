import { Controller } from "@hotwired/stimulus"

// Keeps files from being dropped or pasted into a Trix editor.
export default class extends Controller {
  refuseFile(event) {
    event.preventDefault()
  }
}
