val_html:
    uv run python scripts/validate_html_internal_links.py

val_release:
    uv run python scripts/validate_release.py

val_seo:
    uv run python scripts/validate_seo.py

# Build _site/ and artifact.tar exactly as the deploy workflow does
build:
    bash scripts/build_site.sh _site

# Run every pre-commit check
check: val_html val_release val_seo build
