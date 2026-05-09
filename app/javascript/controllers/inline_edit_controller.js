import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["display", "editor"]

  show(event) {
    event.preventDefault()
    event.stopPropagation()
    this.displayTarget.hidden = true
    this.editorTarget.hidden = false
    const input = this.editorTarget.querySelector("input, select, textarea")
    if (input) {
      input.focus()
      if (input.type === "text" || input.type === "email" || input.tagName === "TEXTAREA") {
        input.select()
      }
    }
  }

  cancel(event) {
    if (event) {
      event.preventDefault()
      event.stopPropagation()
    }
    this.editorTarget.hidden = true
    this.displayTarget.hidden = false
  }

  submitOnEnter(event) {
    if (event.key === "Enter" && event.target.tagName !== "TEXTAREA") {
      event.preventDefault()
      event.target.closest("form").requestSubmit()
    }
    if (event.key === "Escape") {
      this.cancel()
    }
  }

  submitOnChange(event) {
    event.target.closest("form").requestSubmit()
  }
}
