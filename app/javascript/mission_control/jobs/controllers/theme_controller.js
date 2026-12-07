import { Controller } from "@hotwired/stimulus"

// Switches between the light and dark board themes and remembers the choice.
// The layout's inline <head> script applies the saved choice before first paint;
// this controller also applies it on connect in case a CSP blocked that script.
const STORAGE_KEY = "mission_control_jobs.theme"

export default class extends Controller {
  connect() {
    if (!document.documentElement.dataset.theme) this.apply(this.saved || this.system)
  }

  toggle() {
    const next = this.current === "dark" ? "light" : "dark"
    this.apply(next)
    try { localStorage.setItem(STORAGE_KEY, next) } catch {}
  }

  apply(theme) {
    document.documentElement.dataset.theme = theme
    this.element.setAttribute("aria-label", `Switch to ${theme === "dark" ? "light" : "dark"} theme`)
  }

  get current() {
    return document.documentElement.dataset.theme || this.system
  }

  get saved() {
    try { return localStorage.getItem(STORAGE_KEY) } catch { return null }
  }

  get system() {
    return window.matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light"
  }
}
