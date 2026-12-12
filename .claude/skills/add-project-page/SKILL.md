---
name: add-project-page
description: Use when adding, renaming, or restructuring a project case-study page under projects/ (e.g. "add a project page for X", "write up project Y", "rename the gitcraft page"). Covers the HTML skeleton, shared CSS/JS, metadata, and the homepage / JSON-LD / sitemap / README updates that must ship in the same change.
---

# Add a Project Page

Project pages are standalone static HTML under `projects/`. There is no build step and no templating, so every page carries its own `<head>`, header, and footer. **Start by copying the closest existing page** rather than writing from scratch:

- Has a hero screenshot → copy `projects/bedarx-pro.html` or `projects/fluent-python.html`
- Logo or no image → copy `projects/gitcraft.html`

Then replace the content and keep the structure.

## Naming
- `projects/<slug>.html`, lowercase kebab-case, no numeric prefixes (e.g. `gitcraft.html`, `uv-jepa.html`).
- The slug is permanent once published: it appears in the canonical URL, sitemap, and JSON-LD. Renaming means updating all of them (see "Required synchronizations").

## Document skeleton

### `<head>`
1. `<html lang="en" data-theme="light">`, charset, viewport.
2. Favicon: `<link rel="icon" type="image/avif" href="/assets/favicon.avif" />`
3. `<title>Project Name — Saqib Bedar</title>` (em dash).
4. Meta `description`, `keywords`, `author`, `robots` (`index,follow,max-image-preview:large`), `theme-color`.
5. `<link rel="canonical" href="https://saqibbedar.github.io/projects/<slug>.html" />`
6. Open Graph (`og:type` = `article`, `article:author`, title, description, url, image) and Twitter card. **All URLs must be absolute.**
7. JSON-LD: one of `CreativeWork` / `SoftwareSourceCode` / `SoftwareApplication`, author referencing `https://saqibbedar.github.io/#person`, plus a `BreadcrumbList` (Home → Projects → this page). See the `seo-structured-data` skill.
8. Fonts: Inter + Newsreader through Google Fonts (copy the `preconnect` and stylesheet tags exactly).
9. Styles: `../css/global.css`, then `../css/projects.css`.
10. Inline theme script (reads `localStorage.theme`). Copy it verbatim from an existing page so there's no flash of the wrong theme.

### `<body>`
- `<a class="skip-link" href="#main">Skip to content</a>`
- `.site-frame` wrapper (width comes from `--frame-width` in `css/global.css`, currently 820px).
- `header.topbar` with the brand `<span>SaqibBedar</span>` and `../`-relative links to Home, Resume, GitHub.
- `main#main.project`:
  - `a.project-back` → `../#projects`
  - `header.project-header`: h1, tagline, `.badge-row`, `.project-links`
  - Optional image: `<div class="img-frame hero-frame" data-img-frame><img …></div>` (gets the loading skeleton), or `.project-hero-logo img`
  - Sections: Overview, Architecture/Methodology, Highlights, Quick Facts / Key Results, Built With
  - Optional supervisor/collaborator acknowledgement
- `footer.site-footer` containing `© <span data-year></span> Saqib Bedar`
- Scripts:
  - Always: `<script defer src="../js/global.js"></script>`
  - If the page uses `data-img-frame`: also `<script defer src="../js/projects.js"></script>`

## Relative paths (from `projects/`)
| Target | Path |
|---|---|
| Home | `../` |
| Assets | `../assets/...` |
| CSS / JS | `../css/...`, `../js/...` |
| Resume | `../resume/resume.html` |
| Other project | `./<slug>.html` |

Favicon is the one root-absolute path (`/assets/favicon.avif`). Keep it as it is.

## Required synchronizations (same change)
1. `index.html`: add an `.entry` article in `#projects` (see the `homepage-content` skill).
2. `index.html`: add a `subjectOf` entry in the `<head>` JSON-LD with the same URL.
3. `sitemap.xml`: add a `<url>` with `<loc>` and today's `<lastmod>`.
4. `README.md`: add the file to the repository file map.

## Verify before finishing
```bash
just check   # links, sitemap/canonical/JSON-LD, release config, deploy dry-run
```
Then cross-check that the slug appears in all four places:
```bash
grep -l "<slug>.html" index.html sitemap.xml README.md
```
All three files should be listed, and `index.html` should match twice (card and JSON-LD).
