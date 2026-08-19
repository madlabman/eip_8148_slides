# AGENTS.md

Guidance for working on this reveal.js slide deck (for both humans and coding agents).

## What this project is

A single reveal.js presentation about **EIP-8148**. There is no build step and no
bundler. reveal.js is loaded from a CDN at a pinned version; the repo only holds
the slide content.

## Layout

| Path                          | Purpose                                                        |
| ----------------------------- | ------------------------------------------------------------- |
| `index.html`                  | reveal.js boilerplate: CDN `<link>`/`<script>`, plugin setup. |
| `slides.md`                   | **All slide content.** This is where you write the talk.      |
| `assets/`                     | Images (create as needed). Reference as `assets/foo.png`.     |
| `justfile`                    | Task recipes (`just serve`).                                  |
| `.github/workflows/pages.yml` | Deploys to GitHub Pages on push to `main`.                    |
| `README.md`                   | Human-facing quickstart.                                      |

## The golden rule: edit `slides.md`, not `index.html`

Almost all changes are content changes and belong in `slides.md`. Only touch
`index.html` to change the theme, plugins, reveal.js version, or global config.

## Writing slides (`slides.md` syntax)

Content is Markdown parsed by the reveal.js Markdown plugin.

- `---` alone on a line -> new **horizontal** slide (main track).
- `--` alone on a line -> new **vertical** slide (drill-down under current slide).
- `Note:` -> everything after it is a **speaker note** for that slide (press `S`).
- Per-slide attributes:
  `<!-- .slide: data-background-color="#1b1b2f" -->` (place right after the heading).
- Per-element attributes (e.g. incremental reveal):
  `- point <!-- .element: class="fragment" -->`
- Code blocks: fenced ```` ```lang ````; syntax highlighting is automatic.
  Add `[|1-3|5]` after the language for line-by-line highlighting steps.
- Math: KaTeX is enabled. Write it **plain**, not in backticks — a code span
  (backticks) is skipped by KaTeX and renders literally. Use `$$ e = mc^2 $$`
  for block math and `\( ... \)` for inline. If Markdown mangles underscores,
  escape them (`a\_i`).

Keep one idea per slide. Prefer fragments over cramming. Put optional depth on
vertical slides so the main track stays linear.

## Local preview

```sh
just serve   # -> http://localhost:8000  (Ctrl-C to stop)
```

You **must** use a server: `slides.md` is fetched over HTTP, so opening
`index.html` via `file://` shows a blank deck. Navigate with arrow keys; `S` for
speaker view, `?` for the help overlay, `Esc` for the slide overview.

## PDF export (manual)

Done by hand in the browser (no automated recipe):

1. `just serve`
2. Open <http://localhost:8000/?print-pdf> in Chrome/Chromium.
3. Ctrl/Cmd-P -> Save as PDF -> Margins **None**, Background graphics **on**.

## Deployment

Push to `main`; GitHub Actions publishes to Pages
(`https://<username>.github.io/eip_8148_slides/`). Enable it once under
**Settings -> Pages -> Source: GitHub Actions**. Paths are relative, so the deck
works both locally and under the project subpath.

## Conventions & constraints for agents

- Do **not** vendor reveal.js or add a bundler/node_modules to the repo; keep it
  dependency-free. reveal.js stays on the CDN.
- reveal.js version is pinned in `index.html` (search `reveal.js@`). To upgrade,
  bump every CDN URL to the same version and preview before committing.
- New images -> `assets/`; reference with relative paths.
- After content changes, verify with `just serve` that the deck loads and slide
  count looks right before considering the task done.
- Don't commit generated PDFs (they're git-ignored).
