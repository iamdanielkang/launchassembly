import { Controller } from "@hotwired/stimulus"

// Manages the recipient picker on the New Invoice form.
//
//   data-controller="invoice-recipients"
//
// Each existing-contact row exposes:
//   data-invoice-recipients-target="row"
//   data-id="<contact.id>"  (or "new" for the inline-create row)
// containing:
//   <input type="checkbox" data-invoice-recipients-target="checkbox" data-id="...">
//   <button data-action="click->invoice-recipients#setPrimary" data-id="...">★</button>
//
// And a hidden field:
//   <input type="hidden" name="invoice[primary_contact_id]" data-invoice-recipients-target="primary">
//
// Behaviour:
// - Clicking the star sets that row as primary AND auto-checks its checkbox.
// - Unchecking a primary auto-elects another checked row, or clears primary.
// - Typing in the new-contact name field auto-checks the new-contact row.
export default class extends Controller {
  static targets = ["row", "checkbox", "primary", "newName", "newEmail"]

  connect() {
    // If no primary set yet but there's exactly one checkbox checked, mark it primary.
    if (!this.primaryTarget.value) {
      const checked = this.checkboxTargets.filter((c) => c.checked)
      if (checked.length === 1) this._setPrimary(checked[0].dataset.id)
    }
    this._render()
  }

  setPrimary(event) {
    event.preventDefault()
    const id = event.currentTarget.dataset.id
    this._setPrimary(id)
    // Ensure the matching checkbox is on. New-contact row has no checkbox; it's
    // implicitly included when the name field is filled.
    const cb = this.checkboxTargets.find((c) => c.dataset.id === id)
    if (cb) cb.checked = true
    this._render()
  }

  toggle(event) {
    const cb = event.currentTarget
    if (!cb.checked && this.primaryTarget.value === cb.dataset.id) {
      // Unchecking the primary; pick another or clear.
      const next = this.checkboxTargets.find((c) => c.checked && c !== cb)
      this._setPrimary(next?.dataset.id || "")
    }
    if (cb.checked && !this.primaryTarget.value) {
      this._setPrimary(cb.dataset.id)
    }
    this._render()
  }

  newContactInput() {
    // Treat a filled new-contact row as implicitly included.
    const filled = this.hasNewNameTarget && this.newNameTarget.value.trim().length > 0
    if (filled && !this.primaryTarget.value) this._setPrimary("new")
    if (!filled && this.primaryTarget.value === "new") this._setPrimary("")
    this._render()
  }

  _setPrimary(id) {
    this.primaryTarget.value = id
  }

  _render() {
    const primaryId = this.primaryTarget.value
    this.rowTargets.forEach((row) => {
      const id = row.dataset.id
      const star = row.querySelector("[data-star]")
      if (!star) return
      if (id === primaryId) {
        star.textContent = "★"
        star.classList.remove("text-slate-600")
        star.classList.add("text-amber-400")
      } else {
        star.textContent = "☆"
        star.classList.add("text-slate-600")
        star.classList.remove("text-amber-400")
      }
    })
  }
}
