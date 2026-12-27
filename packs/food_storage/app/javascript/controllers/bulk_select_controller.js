import { Controller } from "@hotwired/stimulus"

// Selects rows of a table to act on together: a "select all" box, and a submit button showing how many are selected.
export default class extends Controller {
  static targets = ["all", "row", "submit", "count"]

  connect() {
    if (this.hasSubmitTarget) this.update()
  }

  toggleAll() {
    this.rowTargets.forEach((row) => { row.checked = this.allTarget.checked })
    this.update()
  }

  update() {
    const selected = this.rowTargets.filter((row) => row.checked).length
    this.allTarget.checked = selected === this.rowTargets.length
    this.allTarget.indeterminate = selected > 0 && selected < this.rowTargets.length
    this.submitTarget.disabled = selected === 0
    this.countTarget.textContent = selected > 0 ? `(${selected})` : ""
  }
}
