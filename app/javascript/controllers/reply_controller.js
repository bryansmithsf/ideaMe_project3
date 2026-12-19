import { Controller } from "@hotwired/stimulus"

// Shows and hides the reply form under a comment.
export default class extends Controller {
  static targets = [ "form" ]

  toggle(event) {
    event.preventDefault()
    this.formTarget.classList.toggle("d-none")
  }
}
