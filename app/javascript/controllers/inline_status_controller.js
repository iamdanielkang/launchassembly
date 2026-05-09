import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form"]

  change(event) {
    const scrollY = window.scrollY
    event.target.blur()
    this.formTarget.requestSubmit()
    document.addEventListener('turbo:submit-end', () => {
      requestAnimationFrame(() => window.scrollTo({ top: scrollY, behavior: 'instant' }))
    }, { once: true })
  }
}
