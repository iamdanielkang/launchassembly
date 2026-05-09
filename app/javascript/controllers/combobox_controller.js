import { Controller } from "@hotwired/stimulus"

// A dark-themed, fully-styled dropdown to replace native <select>.
//
//   data-controller="combobox"
//   data-combobox-options-value='[{"value":"1","label":"Acme Pty Ltd"}]'
//   data-combobox-selected-value="1"                 // optional initial value
//   data-combobox-name-value="opportunity[company_id]"
//   data-combobox-placeholder-value="— No company —"
//   data-combobox-searchable-value="true"            // optional, default true
//   data-combobox-creatable-value="true"             // optional, shows "+ Create '<query>'"
//   data-combobox-create-name-value="opportunity[new_company_name]" // hidden field for typed-create value
//   data-combobox-blank-value="true"                 // optional, allow clearing back to the placeholder
//   data-combobox-actions-value='[{"label":"Generate company name from contact","event":"generate-company"}]'
//
// Emits `combobox:change` whenever the selection changes (custom action items
// emit `combobox:action` with the configured event name in `event.detail.event`).
export default class extends Controller {
  static targets = ["hidden", "createName", "button", "buttonLabel", "panel", "search", "list", "actions"]
  static values = {
    options:     { type: Array,   default: [] },
    selected:    { type: String,  default: "" },
    name:        { type: String,  default: "" },
    placeholder: { type: String,  default: "Select…" },
    searchable:  { type: Boolean, default: true  },
    creatable:   { type: Boolean, default: false },
    createName:  { type: String,  default: "" },
    createLabel: { type: String,  default: "Create" },
    blank:       { type: Boolean, default: true  },
    actions:     { type: Array,   default: [] }
  }

  connect() {
    this.query = ""
    this.activeIndex = 0
    this._onDocClick = (e) => { if (!this.element.contains(e.target)) this.close() }
    this._onKeydown  = (e) => { if (e.key === "Escape" && !this.panelTarget.hidden) this.close() }
    document.addEventListener("click", this._onDocClick)
    document.addEventListener("keydown", this._onKeydown)
    this.refreshButton()
  }

  disconnect() {
    document.removeEventListener("click", this._onDocClick)
    document.removeEventListener("keydown", this._onKeydown)
  }

  toggle(event) {
    event.preventDefault()
    if (this.panelTarget.hidden) this.open()
    else this.close()
  }

  open() {
    this.panelTarget.hidden = false
    this.query = ""
    if (this.hasSearchTarget) {
      this.searchTarget.value = ""
      requestAnimationFrame(() => this.searchTarget.focus())
    }
    this.activeIndex = 0
    this.renderList()
  }

  close() {
    this.panelTarget.hidden = true
  }

  filter(event) {
    this.query = event.target.value
    this.activeIndex = 0
    this.renderList()
  }

  keydown(event) {
    const items = this.currentItems()
    if (event.key === "ArrowDown") {
      event.preventDefault()
      this.activeIndex = Math.min(this.activeIndex + 1, items.length - 1)
      this.renderList()
    } else if (event.key === "ArrowUp") {
      event.preventDefault()
      this.activeIndex = Math.max(this.activeIndex - 1, 0)
      this.renderList()
    } else if (event.key === "Enter") {
      event.preventDefault()
      const item = items[this.activeIndex]
      if (item) this.applyItem(item)
    }
  }

  selectOption(event) {
    const value = event.currentTarget.dataset.value
    const create = event.currentTarget.dataset.create
    if (create !== undefined) {
      this.applyItem({ kind: "create", create })
    } else if (value === "") {
      this.applyItem({ kind: "blank" })
    } else {
      const opt = this.optionsValue.find((o) => String(o.value) === String(value))
      this.applyItem({ kind: "option", option: opt })
    }
  }

  runAction(event) {
    const evt = event.currentTarget.dataset.event
    this.dispatch("action", { detail: { event: evt }, bubbles: true })
    this.close()
  }

  // Programmatic API: set an arbitrary "newly created" value (used by other
  // controllers, e.g. "generate company name from contact").
  setCreate({ name, label }) {
    this.applyItem({ kind: "create", create: name, label: label || name })
  }

  // Programmatic API: select an existing option by value.
  setValue(value) {
    const opt = this.optionsValue.find((o) => String(o.value) === String(value))
    if (opt) this.applyItem({ kind: "option", option: opt })
    else this.applyItem({ kind: "blank" })
  }

  applyItem(item) {
    if (item.kind === "option") {
      this.hiddenTarget.value = item.option.value
      if (this.hasCreateNameTarget) this.createNameTarget.value = ""
      this.buttonLabelTarget.textContent = item.option.label
      this.buttonLabelTarget.classList.remove("text-slate-500")
      this.buttonLabelTarget.classList.add("text-cream")
    } else if (item.kind === "create") {
      this.hiddenTarget.value = ""
      if (this.hasCreateNameTarget) this.createNameTarget.value = item.create
      this.buttonLabelTarget.textContent = `+ ${item.label || item.create}`
      this.buttonLabelTarget.classList.remove("text-slate-500")
      this.buttonLabelTarget.classList.add("text-cream")
    } else {
      this.hiddenTarget.value = ""
      if (this.hasCreateNameTarget) this.createNameTarget.value = ""
      this.buttonLabelTarget.textContent = this.placeholderValue
      this.buttonLabelTarget.classList.add("text-slate-500")
      this.buttonLabelTarget.classList.remove("text-cream")
    }
    this.dispatch("change", { bubbles: true })
    this.close()
  }

  refreshButton() {
    const sel = this.selectedValue
    const opt = sel ? this.optionsValue.find((o) => String(o.value) === String(sel)) : null
    if (opt) {
      this.hiddenTarget.value = opt.value
      this.buttonLabelTarget.textContent = opt.label
      this.buttonLabelTarget.classList.remove("text-slate-500")
      this.buttonLabelTarget.classList.add("text-cream")
    } else {
      this.buttonLabelTarget.textContent = this.placeholderValue
      this.buttonLabelTarget.classList.add("text-slate-500")
      this.buttonLabelTarget.classList.remove("text-cream")
    }
  }

  currentItems() {
    const q = this.query.trim().toLowerCase()
    const filtered = this.optionsValue.filter((o) => !q || o.label.toLowerCase().includes(q))
    const items = filtered.map((o) => ({ kind: "option", option: o }))
    if (this.blankValue && !q) items.unshift({ kind: "blank" })
    if (this.creatableValue && q && !filtered.some((o) => o.label.toLowerCase() === q)) {
      items.push({ kind: "create", create: this.query.trim() })
    }
    return items
  }

  renderList() {
    const items = this.currentItems()
    this.listTarget.innerHTML = ""

    if (items.length === 0) {
      const empty = document.createElement("div")
      empty.className = "px-3 py-2 text-slate-500 text-sm italic"
      empty.textContent = "No matches"
      this.listTarget.appendChild(empty)
      return
    }

    items.forEach((item, idx) => {
      const row = document.createElement("button")
      row.type = "button"
      row.className = [
        "w-full text-left px-3 py-2 text-sm transition-colors flex items-center gap-2 cursor-pointer",
        idx === this.activeIndex ? "bg-amber-500/10 text-cream" : "text-slate-300 hover:bg-slate-800/70 hover:text-cream"
      ].join(" ")
      row.dataset.action = "click->combobox#selectOption mousemove->combobox#hover"
      row.dataset.index = idx

      if (item.kind === "blank") {
        row.dataset.value = ""
        row.innerHTML = `<span class="text-slate-500">${this.placeholderValue}</span>`
      } else if (item.kind === "create") {
        row.dataset.create = item.create
        row.innerHTML = `<span class="text-amber-400">+ ${this.createLabelValue} "${this.escape(item.create)}"</span>`
      } else {
        row.dataset.value = item.option.value
        row.textContent = item.option.label
      }
      this.listTarget.appendChild(row)
    })
  }

  hover(event) {
    const idx = parseInt(event.currentTarget.dataset.index, 10)
    if (!Number.isFinite(idx) || idx === this.activeIndex) return
    this.activeIndex = idx
    this.renderList()
  }

  escape(s) {
    return String(s).replace(/[&<>"']/g, (c) => ({ "&":"&amp;","<":"&lt;",">":"&gt;","\"":"&quot;","'":"&#39;" }[c]))
  }
}
