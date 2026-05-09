import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source"]

  copy(event) {
    const button = event.currentTarget
    const text = button.dataset.clipboardText || this.sourceTarget.textContent
    navigator.clipboard.writeText(text).then(() => {
      const original = button.textContent
      button.textContent = "Copied!"
      setTimeout(() => { button.textContent = original }, 1500)
    })
  }
}
