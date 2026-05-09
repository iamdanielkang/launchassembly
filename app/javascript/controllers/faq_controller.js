import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["item", "content", "icon"]

  toggle(event) {
    const button = event.currentTarget
    const item = button.closest("[data-faq-target='item']")
    const content = item.querySelector("[data-faq-target='content']")
    const icon = item.querySelector("[data-faq-target='icon']")
    
    const isOpen = content.classList.contains("open")
    
    // Close all other items
    this.contentTargets.forEach((c, index) => {
      c.classList.remove("open")
      if (this.iconTargets[index]) {
        this.iconTargets[index].style.transform = "rotate(0deg)"
      }
    })
    
    // Toggle current item
    if (!isOpen) {
      content.classList.add("open")
      icon.style.transform = "rotate(180deg)"
    }
  }
}

