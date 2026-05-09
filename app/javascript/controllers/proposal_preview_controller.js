import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["textarea", "preview", "editButton", "previewButton"]
  static values = { url: String }

  async show() {
    const body = this.textareaTarget.value
    const response = await fetch(this.urlValue, {
      method: "POST",
      headers: {
        "Content-Type": "application/x-www-form-urlencoded",
        "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]').content
      },
      body: new URLSearchParams({ body })
    })
    const html = await response.text()

    this.previewTarget.innerHTML = html
    this.textareaTarget.classList.add("hidden")
    this.previewTarget.classList.remove("hidden")
    this.previewButtonTarget.classList.add("hidden")
    this.editButtonTarget.classList.remove("hidden")
  }

  hide() {
    this.textareaTarget.classList.remove("hidden")
    this.previewTarget.classList.add("hidden")
    this.editButtonTarget.classList.add("hidden")
    this.previewButtonTarget.classList.remove("hidden")
  }
}
