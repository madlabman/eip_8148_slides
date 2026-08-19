# EIP-8148 slides

reveal.js deck. reveal.js itself is loaded from a CDN (pinned version), so this
repo only contains the slide content.

## Edit

Write slides in [`slides.md`](slides.md). Rules:

- `---` on its own line separates horizontal slides.
- `--` on its own line creates a vertical slide (drill-down).
- `Note:` starts speaker notes for the current slide (press `S` in the browser).
- Per-slide attributes: `<!-- .slide: data-background-color="#000" -->`
- Per-element attributes (e.g. fragments): `<!-- .element: class="fragment" -->`

Put images in `assets/` (create it as needed) and reference them like
`![](assets/foo.png)`.

## Preview locally

```sh
just serve   # http://localhost:8000  (Ctrl-C to stop)
```

A server is required because `slides.md` is fetched over HTTP — opening
`index.html` directly via `file://` will not load the content.

## PDF backup

Export from the browser (the reveal.js print stylesheet handles layout):

1. Run `just serve`.
2. Open <http://localhost:8000/?print-pdf> in Chrome/Chromium.
3. Print (Ctrl/Cmd-P) → **Save as PDF**, with:
   - Margins: **None**
   - Background graphics: **on**

See the reveal.js [PDF export docs](https://revealjs.com/pdf-export/) for details.

## Publish to GitHub Pages

1. Push this repo to GitHub with the default branch `main`.
2. Repo **Settings → Pages → Build and deployment → Source: GitHub Actions**.
3. Every push to `main` deploys via `.github/workflows/pages.yml`.

Deck URL: `https://<username>.github.io/<repo>/`

## Upgrade reveal.js

Bump the version in the CDN URLs in [`index.html`](index.html) (search for
`reveal.js@`).
