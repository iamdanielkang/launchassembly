import { Controller } from "@hotwired/stimulus"
import { DirectUpload } from "@rails/activestorage"

export default class extends Controller {
  static targets = ["textarea", "status"]

  connect() {
    this.textareaTarget.addEventListener("paste", this.handlePaste.bind(this))
    this.textareaTarget.addEventListener("drop", this.handleDrop.bind(this))
    this.textareaTarget.addEventListener("dragover", this.handleDragover.bind(this))
  }

  handleDragover(event) {
    event.preventDefault()
  }

  handlePaste(event) {
    const items = event.clipboardData?.items
    if (!items) return

    for (const item of items) {
      if (item.type.startsWith("image/")) {
        event.preventDefault()
        this.uploadFile(item.getAsFile())
        return
      }
    }
  }

  handleDrop(event) {
    event.preventDefault()
    const files = event.dataTransfer?.files
    if (!files) return

    for (const file of files) {
      if (file.type.startsWith("image/")) {
        this.uploadFile(file)
      }
    }
  }

  uploadFile(file) {
    this.showStatus("Uploading image...")

    const url = "/rails/active_storage/direct_uploads"
    const upload = new DirectUpload(file, url, this)

    upload.create((error, blob) => {
      if (error) {
        this.showStatus("Upload failed. Try again.")
        console.error("DirectUpload error:", error)
      } else {
        const imageUrl = `/rails/active_storage/blobs/redirect/${blob.signed_id}/${blob.filename}`
        this.insertAtCursor(`![${blob.filename}](${imageUrl})`)
        this.appendHiddenField(blob.signed_id)
        this.showStatus("")
      }
    })
  }

  directUploadWillStoreFileWithXHR(request) {
    request.upload.addEventListener("progress", (event) => {
      if (event.lengthComputable) {
        const percent = Math.round((event.loaded / event.total) * 100)
        this.showStatus(`Uploading... ${percent}%`)
      }
    })
  }

  insertAtCursor(text) {
    const textarea = this.textareaTarget
    const start = textarea.selectionStart
    const end = textarea.selectionEnd
    const before = textarea.value.substring(0, start)
    const after = textarea.value.substring(end)
    textarea.value = before + "\n" + text + "\n" + after
    textarea.selectionStart = textarea.selectionEnd = start + text.length + 2
    textarea.dispatchEvent(new Event("input", { bubbles: true }))
  }

  appendHiddenField(signedId) {
    const hiddenField = document.createElement("input")
    hiddenField.type = "hidden"
    hiddenField.name = "proposal[images][]"
    hiddenField.value = signedId
    this.element.closest("form").appendChild(hiddenField)
  }

  showStatus(message) {
    if (this.hasStatusTarget) {
      this.statusTarget.textContent = message
    }
  }
}
