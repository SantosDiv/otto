import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "toggleButton"]

  connect() {
    this.updateToggleLabel()
  }

  toggle() {
    this.panelTarget.classList.toggle("hidden")
    this.updateToggleLabel()
  }

  close() {
    this.panelTarget.classList.add("hidden")
    this.updateToggleLabel()
  }

  updateToggleLabel() {
    if (!this.hasToggleButtonTarget || !this.hasPanelTarget) {
      return
    }

    const isOpen = !this.panelTarget.classList.contains("hidden")
    this.toggleButtonTarget.textContent = isOpen ? "Fechar chat Otto" : "Abrir chat Otto"
  }
}
