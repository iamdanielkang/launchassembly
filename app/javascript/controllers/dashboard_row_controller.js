import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["oppForm"]

  toggleOpp(event) {
    event.preventDefault()
    event.stopPropagation()
    const showing = !this.oppFormTarget.hidden
    this.oppFormTarget.hidden = showing
    if (!showing) {
      this.oppFormTarget.querySelector("input")?.focus()
    }
  }

  cancel(event) {
    event.preventDefault()
    if (this.hasOppFormTarget) this.oppFormTarget.hidden = true
  }
}
