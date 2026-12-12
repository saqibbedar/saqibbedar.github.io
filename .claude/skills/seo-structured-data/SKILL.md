---
name: seo-structured-data
description: Use when touching meta tags, canonical URLs, Open Graph/Twitter cards, JSON-LD schema, robots.txt, or sitemap.xml anywhere on the site, or when asked to audit or fix SEO. Keeps the ProfilePage/Person graph, BreadcrumbLists, and sitemap consistent across the homepage, resume, and project pages.
---

# SEO & Structured Data

Site origin: `https://saqibbedar.github.io`. Every canonical, OG, and JSON-LD URL is absolute and uses this origin.

## Metadata map
| Page | Canonical URL | Schema type | Key entities |
|---|---|---|---|
| `index.html` | `https://saqibbedar.github.io/` | `ProfilePage` | `Person` with `knowsAbout`, `sameAs`, `hasCredential`, `subjectOf` |
| `projects/<slug>.html` | `https://saqibbedar.github.io/projects/<slug>.html` | `CreativeWork` / `SoftwareSourceCode` / `SoftwareApplication` | Project entity + `BreadcrumbList` |
| `resume/resume.html` | `https://saqibbedar.github.io/resume/resume.html` | `ProfilePage` | `Person` with employment and credentials |

## Integrity rules
1. **One Person ID**: `"@id": "https://saqibbedar.github.io/#person"`. It's defined on the homepage, and project pages reference it as author. Don't define a second Person with a different `@id`.
2. **`subjectOf` matches `#projects`**: every project card on the homepage has a `subjectOf` entry with the identical URL, and the reverse.
3. **Dates**: `datePublished` / `dateModified` use ISO-8601 with offset, `YYYY-MM-DDTHH:MM:SS+05:00`. Sitemap `<lastmod>` uses `YYYY-MM-DD`.
4. **Sitemap covers all public pages**: homepage, resume, and every file in `projects/`. Verification files (`google*.html`, `.well-known/*`) are not listed.
5. **Canonical, `og:url`, and sitemap `<loc>`** are the same string for a given page.
6. **No invented claims**: only real degrees, verified certifications, and published projects. Ask if unsure.
7. JSON-LD must be valid JSON (no trailing commas, no comments).

## Audit
```bash
just val_seo   # scripts/validate_seo.py: every page in sitemap (and the reverse), canonical == sitemap URL, JSON-LD parses
just check     # everything, including link checks and the deploy dry-run
```

Fix anything reported in the same change. When adding a new kind of page (outside `projects/` and `resume/`), add it to the `pages` map in `scripts/validate_seo.py`.
