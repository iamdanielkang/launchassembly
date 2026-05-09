import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["display", "editor", "select", "newFields"]

  show(event) {
    event.preventDefault()
    event.stopPropagation()
    this.displayTarget.hidden = true
    this.editorTarget.hidden = false
    this.selectTarget.focus()
  }

  cancel(event) {
    if (event) {
      event.preventDefault()
      event.stopPropagation()
    }
    this.editorTarget.hidden = true
    this.displayTarget.hidden = false
    if (this.hasNewFieldsTarget) {
      this.newFieldsTarget.hidden = true
    }
  }

  changed() {
    if (this.selectTarget.value === "__new__") {
      this.newFieldsTarget.hidden = false
      this.newFieldsTarget.querySelector("input")?.focus()
    } else {
      if (this.hasNewFieldsTarget) {
        this.newFieldsTarget.hidden = true
      }
      this.selectTarget.closest("form").requestSubmit()
    }
  }

  submitOnEnter(event) {
    if (event.key === "Enter") {
      event.preventDefault()
      event.target.closest("form").requestSubmit()
    }
    if (event.key === "Escape") {
      this.cancel()
    }
  }
}
