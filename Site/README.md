# NOIR: Interrogation — Website

Legal and marketing pages for the NOIR: Interrogation app — a noir detective
game where you question AI suspects and catch the liar. "Pocket Film-Noir"
design system (deep black, brass spotlight, Fraunces + Newsreader + JetBrains
Mono), matching the in-app type and palette canon. See `../DESIGN.md`.

## Files

```
Site/
├── index.html     // Landing page     → served at /
├── privacy.html   // Privacy Policy    → served at /privacy
├── support.html   // Support & FAQ     → served at /support
└── style.css      // Shared styles
```

Three pages: landing, privacy, support. Contact email throughout:
`boytik@actvox.dev` (swap if you publish under a different support address).

## Hosting (Cloudflare Pages — recommended)

1. <https://dash.cloudflare.com> → **Workers & Pages** → **Create** →
   **Pages** → **Upload assets**.
2. Name the project (e.g. `noir-interrogation-site`) and drag in the **contents
   of this `Site/` folder** (the 4 files, not the folder itself).
3. Deploy. You get a URL like `https://noir-interrogation-site.pages.dev`.

Cloudflare Pages serves clean URLs, so the pages are reachable at:

- `https://noir-interrogation-site.pages.dev/`
- `https://noir-interrogation-site.pages.dev/privacy`
- `https://noir-interrogation-site.pages.dev/support`

Any other static host (GitHub Pages, Netlify, Vercel) works the same way.

## Wiring the URLs into the app

Once hosted, use these URLs where the app needs them:

- **App Store Connect** → Privacy Policy URL = `…/privacy`, Support URL = `…/support`.
- **In-app** legal links (Settings) → point to the same URLs.

## Privacy disclosures reflected here

The privacy page already covers what the app uses:

- **Interrogation text** the player types is sent to the backend (Cloudflare
  Worker → **Groq**) to generate suspect replies.
- **Firebase** — Cloud Messaging (push notifications) and Analytics.
- **AppsFlyer** — install attribution (IDFA only with ATT consent).
- **Local-only** game data (results, settings) stored on the device.

If you add or drop a service later, update `privacy.html` (and the "Last
updated" date) to match.

## Notes

- Fonts load from Google Fonts CDN (Fraunces, Newsreader, JetBrains Mono) —
  no setup. Same families as the iOS app (see `../DESIGN.md`).
- If you operate under a registered company name, add it to the Privacy Policy
  (it currently refers to the app, "NOIR: Interrogation", and the contact email).
- Keep the "Last updated" date in `privacy.html` current when the policy changes.
