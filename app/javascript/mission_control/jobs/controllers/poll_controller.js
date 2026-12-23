import { Controller } from "@hotwired/stimulus"

const STORAGE_KEY = "missionControlJobs.livePoll"

export default class extends Controller {
  static targets = ["toggle"]
  static values = { interval: Number }

  connect() {
    this.disconnected = false
    this.enabled = this.readStorage()

    if (!this.hasToggleTarget) return

    this.syncToggle()
    if (this.enabled && this.supported()) this.schedule()
  }

  disconnect() {
    this.disconnected = true
    clearTimeout(this.timer)
  }

  toggle() {
    this.setEnabled(!this.enabled)
  }

  beforeMorphElement(event) {
    const element = event.target
    const isToggle = this.hasToggleTarget && element === this.toggleTarget
    const beingEdited = element === document.activeElement && element.matches("input, select, textarea")
    const noFlashInNewPage = element.hasAttribute("data-poll-keep") && !event.detail.newElement?.children.length

    if (isToggle || beingEdited || noFlashInNewPage) event.preventDefault()
  }

  poll() {
    if (!this.busy()) Turbo.visit(window.location.href, { action: "replace" })
    this.schedule()
  }

  busy() {
    return document.hidden || !!document.querySelector("[aria-busy]")
  }

  schedule() {
    if (!this.disconnected) this.timer = setTimeout(() => this.poll(), this.intervalValue)
  }

  setEnabled(enabled) {
    this.enabled = enabled
    this.writeStorage(enabled)
    this.syncToggle()
    clearTimeout(this.timer)
    if (enabled) this.poll()
  }

  supported() {
    return !!window.Turbo?.StreamActions?.refresh
  }

  readStorage() {
    try {
      return localStorage.getItem(STORAGE_KEY) === "enabled"
    } catch {
      return false
    }
  }

  writeStorage(enabled) {
    try {
      if (enabled) {
        localStorage.setItem(STORAGE_KEY, "enabled")
      } else {
        localStorage.removeItem(STORAGE_KEY)
      }
    } catch {}
  }

  syncToggle() {
    this.toggleTarget.classList.toggle("is-hidden", !this.supported())
    const button = this.toggleTarget.querySelector("button")
    button.setAttribute("aria-pressed", String(this.enabled))
    button.classList.toggle("is-success", this.enabled)
  }
}
