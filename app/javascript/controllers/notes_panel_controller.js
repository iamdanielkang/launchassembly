import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "overlay"]

  connect() {
    this.handleKeydown = this.handleKeydown.bind(this)
    this.handleFrameLoad = this.handleFrameLoad.bind(this)
    this.element.addEventListener("turbo:frame-load", this.handleFrameLoad)
  }

  disconnect() {
    this.element.removeEventListener("turbo:frame-load", this.handleFrameLoad)
    document.removeEventListener("keydown", this.handleKeydown)
    document.body.style.overflow = ""
  }

  open() {
    this.panelTarget.classList.remove("translate-x-full")
    this.overlayTarget.classList.remove("hidden")
    document.body.style.overflow = "hidden"
    document.addEventListener("keydown", this.handleKeydown)
  }

  close() {
    this.panelTarget.classList.add("translate-x-full")
    this.overlayTarget.classList.add("hidden")
    document.body.style.overflow = ""
    document.removeEventListener("keydown", this.handleKeydown)
  }

  handleKeydown(event) {
    if (event.key === "Escape") {
      this.close()
    }
  }

  handleFrameLoad() {
    const textarea = this.element.querySelector('[data-notes-panel-target="textarea"]')
    if (textarea) textarea.focus()
  }

  submitEnd(event) {
    if (event.detail.success) {
      const textarea = this.element.querySelector('[data-notes-panel-target="textarea"]')
      if (textarea) textarea.value = ""
    }
  }
}
