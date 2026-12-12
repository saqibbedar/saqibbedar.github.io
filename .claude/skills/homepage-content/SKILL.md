---
name: homepage-content
description: Use when editing index.html content: hero/bio, presence links, project cards, skills pills, experience, education, or the Now section (e.g. "add X to my skills", "update my bio", "feature project Y", "reorder projects"). Defines the .entry / pill / status-pill markup and the copy voice.
---

# Homepage Content

`index.html` is a single static page wrapped in `.site-frame` (`--frame-width`, 820px). Styles live in `css/global.css` and `css/index.css`. Match existing markup exactly. Don't invent new classes when an existing pattern fits.

## Section order (keep it)
1. `header.topbar`: avatar, brand, external links (GitHub, Resume, Email), theme toggle, mobile menu toggle
2. `nav.mobile-menu`: mobile drawer (keep its links in step with the topbar)
3. `main#main`:
   - `section.hero`: `.hero-name` (h1, subtitle, avatar) and `.hero-bio` (bio and location line)
   - `section.presence`: quick links (GitHub, LinkedIn, CV)
   - `section.content-section#projects`: flagship projects first, then compact tools
   - `section.content-section#skills`: grouped domains using `.pill-list` / `.pill`
   - `section.content-section#experience`
   - `section.content-section#education`
   - `section.content-section#now`: current focus and availability (`.fact-list`)
4. `footer.site-footer`: location, `© <span data-year></span>`, contact email

## Entry pattern (`.entry`)
Projects, experience, skill groups, and education all use this:

```html
<article class="entry">
  <div class="entry-icon entry-icon-soft" aria-hidden="true">
    <!-- 24px inline SVG (stroke="currentColor") OR <img> project logo -->
  </div>
  <div class="entry-body">
    <h2>
      <a href="./projects/slug.html">Project Title</a>
      <span class="status-pill">Featured · Active</span>
    </h2>
    <p>Calm, direct description with <strong>key technologies</strong> emphasized.</p>
    <div class="project-links">
      <a href="./projects/slug.html">Case Study</a>
      <a href="https://github.com/..." target="_blank" rel="noreferrer">GitHub</a>
    </div>
    <div class="pill-list">
      <span class="pill primary">Python</span>
      <span class="pill">FastAPI</span>
      <span class="pill learning">PostgreSQL (learning)</span>
    </div>
  </div>
</article>
```

### Component rules
- **Status pills**: `.status-pill` (accent dot) for active or featured work, e.g. `Research · in progress`. `.status-pill.muted` (no dot) for categories, e.g. `Client work`, `Documentation`.
- **Tech pills**: `.pill.primary` for the core language or framework, `.pill` for libraries and domains, and `.pill.learning` (dashed) only for things actively being learned.
- **External links**: always `target="_blank" rel="noreferrer"`.
- **Internal links**: relative (`./projects/...`, `./resume/resume.html`).
- **Decorative icons**: `aria-hidden="true"` on the wrapper.

## Copy voice
- Restrained and evidence-based. State what was built, with what, and any measurable result.
- No unbacked superlatives ("expert", "enterprise-grade", "production-ready", "cutting-edge").
- Don't invent metrics, employers, dates, or credentials. If a fact isn't in the repo or given by the user, ask.

## Coupled changes
- Adding, removing, or renaming a project card means updating the `<head>` JSON-LD `subjectOf` and `sitemap.xml` too (see the `seo-structured-data` and `add-project-page` skills).
- Bump `dateModified` in the homepage JSON-LD when content changes meaningfully.
- Changing topbar links means changing `nav.mobile-menu` to match.

## Verify
```bash
just check     # links, SEO/sitemap, release config, deploy dry-run
```
Then confirm every `./projects/*.html` linked from `#projects` also appears in `subjectOf`.
