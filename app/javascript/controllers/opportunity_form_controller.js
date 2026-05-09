import { Controller } from "@hotwired/stimulus"

// Wires the New/Edit Opportunity form: prefills the name when contact/company
// change (until the user manually edits), and handles "Generate company name
// from contact" by creating a fresh company entry from the selected contact's
// label.
//
//   data-controller="opportunity-form"
//
// Comboboxes inside the form expose themselves with these targets:
//   data-opportunity-form-target="contactCombobox"
//   data-opportunity-form-target="companyCombobox"
//   data-opportunity-form-target="nameField"
export default class extends Controller {
  static targets = ["contactCombobox", "companyCombobox", "nameField"]

  connect() {
    this.userEdited = this.nameFieldTarget.value.trim().length > 0
    this.lastAutoName = this.nameFieldTarget.value
    if (!this.userEdited) this.refreshPrefill()
  }

  // Triggered when the user types in the name field; stops auto-prefill.
  nameInput() {
    if (this.nameFieldTarget.value !== this.lastAutoName) {
      this.userEdited = true
    }
  }

  // Listens for `combobox:change` from either combobox and refreshes the prefill.
  selectionChanged() {
    this.refreshPrefill()
  }

  // Listens for `combobox:action` events from the company combobox.
  actionTriggered(event) {
    if (event.detail.event !== "generate-company") return
    const contactLabel = this.currentContactLabel()
    if (!contactLabel) {
      alert("Pick a contact first.")
      return
    }
    const company = this.companyComboboxTarget["combobox"] || this.controllerFor(this.companyComboboxTarget)
    if (!company) return
    company.setCreate({ name: contactLabel })
    this.refreshPrefill()
  }

  refreshPrefill() {
    if (this.userEdited) return
    const contact = this.currentContactLabel()
    const company = this.currentCompanyLabel()

    let prefill = ""
    if (company && contact) prefill = `${company} - ${contact}`
    else if (company)       prefill = company
    else if (contact)       prefill = contact

    this.nameFieldTarget.value = prefill
    this.lastAutoName = prefill
  }

  currentContactLabel() {
    return this.labelFor(this.contactComboboxTarget)
  }

  currentCompanyLabel() {
    return this.labelFor(this.companyComboboxTarget)
  }

  // Reads the currently-displayed label from a combobox element. Falls back to
  // the createName field for "newly typed" company values.
  labelFor(comboboxEl) {
    if (!comboboxEl) return ""
    const hidden = comboboxEl.querySelector('[data-combobox-target="hidden"]')
    const createName = comboboxEl.querySelector('[data-combobox-target="createName"]')
    const buttonLabel = comboboxEl.querySelector('[data-combobox-target="buttonLabel"]')
    if (createName && createName.value.trim()) return createName.value.trim()
    if (hidden && hidden.value && buttonLabel) return buttonLabel.textContent.trim()
    return ""
  }

  controllerFor(el) {
    return this.application.getControllerForElementAndIdentifier(el, "combobox")
  }
}
