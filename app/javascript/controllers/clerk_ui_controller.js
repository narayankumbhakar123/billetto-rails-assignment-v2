import { Controller } from "@hotwired/stimulus"

function loadScript(src) {
  return new Promise((resolve, reject) => {
    const s = document.createElement("script")
    s.src = src
    s.async = true
    s.crossOrigin = "anonymous"
    s.onload = () => resolve()
    s.onerror = () => reject(new Error(`Failed to load ${src}`))
    document.head.appendChild(s)
  })
}

function loadClerkScript(origin, publishableKey) {
  return new Promise((resolve, reject) => {
    const s = document.createElement("script")
    s.src = `${origin}/npm/@clerk/clerk-js@6/dist/clerk.browser.js`
    s.async = true
    s.crossOrigin = "anonymous"
    s.type = "text/javascript"
    s.dataset.clerkPublishableKey = publishableKey
    s.onload = () => resolve()
    s.onerror = () => reject(new Error("Failed to load Clerk JS"))
    document.head.appendChild(s)
  })
}

async function ensureClerkLoaded(origin, publishableKey) {
  if (window.__clerkLoaded) return window.Clerk

  await loadScript(`${origin}/npm/@clerk/ui@1/dist/ui.browser.js`)
  await loadClerkScript(origin, publishableKey)

  const Clerk = window.Clerk
  if (!Clerk) throw new Error("Clerk global missing after load")

  await Clerk.load({
    ui: { ClerkUI: window.__internal_ClerkUICtor },
  })

  window.__clerkLoaded = true
  return Clerk
}

export default class extends Controller {
  static values = {
    mode: String,
    origin: String,
    publishableKey: String,
    signInUrl: String,
    signUpUrl: String,
    fallbackUrl: String,
  }

  async connect() {
    if (!this.originValue || !this.publishableKeyValue) return

    try {
      const clerk = await ensureClerkLoaded(this.originValue, this.publishableKeyValue)

      const home = this.fallbackUrlValue || "/"

      // Use hash routing so Clerk keeps sub-steps (sso-callback, tasks, etc.) in the fragment.
      // Path routing + request.path made the mount "path" grow each navigation
      // (/sign-in/.../tasks/choose-organization/...) and recurse until the URL exploded.
      if (this.modeValue === "sign-in") {
        clerk.mountSignIn(this.element, {
          routing: "hash",
          signUpUrl: this.hasSignUpUrlValue ? this.signUpUrlValue : undefined,
          fallbackRedirectUrl: home,
          signUpFallbackRedirectUrl: home,
        })
      } else if (this.modeValue === "sign-up") {
        clerk.mountSignUp(this.element, {
          routing: "hash",
          signInUrl: this.hasSignInUrlValue ? this.signInUrlValue : undefined,
          fallbackRedirectUrl: home,
          signInFallbackRedirectUrl: home,
        })
      } else if (this.modeValue === "user-button") {
        clerk.mountUserButton(this.element, {
          afterSignOutUrl: this.fallbackUrlValue || "/",
        })
      }
    } catch (e) {
      console.error("[Clerk]", e)
      this.element.innerHTML =
        `<p class="flash flash--alert">Could not load Clerk. Check the browser console and your Clerk dashboard (allowed origins).</p>`
    }
  }

  disconnect() {
    const c = window.Clerk
    if (!c || !this.originValue) return
    try {
      if (this.modeValue === "sign-in" && c.unmountSignIn) c.unmountSignIn(this.element)
      else if (this.modeValue === "sign-up" && c.unmountSignUp) c.unmountSignUp(this.element)
      else if (this.modeValue === "user-button" && c.unmountUserButton) c.unmountUserButton(this.element)
    } catch (_) {
      /* ignore */
    }
  }
}
