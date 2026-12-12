---
name: deploy-static-files
description: Use when adding a new top-level file or folder that must be served (verification files, .well-known/*, a new section directory, favicons, manifests), or when changing .github/workflows/deploy.yml, scripts/build_site.sh, or bumping Pages actions. Explains the publish allow-list and the dotfile pitfall.
---

# Deploying Static Files

The site deploys through GitHub Actions (`.github/workflows/deploy.yml`), not the branch-based Pages build. Jekyll never runs, so `.nojekyll` and `_config.yml` have no effect.

## The publish allow-list: `scripts/build_site.sh`
That script is the single source of truth for what gets deployed. `deploy.yml`, the CI deploy dry-run (`ci.yml`), and `just build` all call it. It:
1. Copies only the paths in `FILES=(…)` and `DIRS=(…)` into `_site/`.
2. Tars `_site/` into the Pages `artifact.tar`.
3. Fails if any path in `MUST_SHIP=(…)` is missing from the tarball.

**Anything not listed is not deployed.** When adding a new served path:
1. Add it to `FILES` or `DIRS` in `scripts/build_site.sh`.
2. If the site breaks without it, add it to `MUST_SHIP`, and to `required_files` in `.github/workflows/ci.yml` and `scripts/validate_release.py`.
3. Never ship repo-only material (`.claude/`, `docs/`, `scripts/`, `Justfile`, `*.md`).

## Dotfiles and `.well-known/`
`actions/upload-pages-artifact@v4` tars with `--exclude=".[^/]*"` and has no opt-out, so it would silently drop `.well-known/`. For that reason `build_site.sh` builds `artifact.tar` itself, and `deploy.yml` uploads it with `actions/upload-artifact@v4` under the name `github-pages`, which is what `actions/deploy-pages` reads.

Don't swap back to `upload-pages-artifact@v4` unless a later version adds a way to include hidden files. Check its `action.yml` first.

## Verify
```bash
just check      # includes `just build`, the deploy dry-run
tar -tf artifact.tar | grep well-known
```
After a real deploy: `curl -i https://saqibbedar.github.io/.well-known/discord` should return `200` with the exact file contents.
