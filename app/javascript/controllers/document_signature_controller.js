import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "preview"]

  preview() {
    this.previewTarget.textContent = this.inputTarget.value
  }
}
