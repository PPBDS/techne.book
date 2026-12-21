# Techne

Source for the *Techne* book by David Kane. The accompanying `techne.tutorials` R package lives in [PPBDS/techne.tutorials](https://github.com/PPBDS/techne.tutorials).

- **Book:** <https://ppbds.github.io/techne.book/>
- **Tutorials package:** <https://github.com/PPBDS/techne.tutorials> (site: <https://ppbds.github.io/techne.tutorials/>)

## Repository layout

- `book/` — Quarto book source (`*.qmd` chapters, `_quarto.yml`, supporting images and data)
- `AGENTS.md` — Authoring rules and synchronization contract with `PPBDS/techne.tutorials`
- `.github/workflows/` — CI: check tutorial sync, render, and deploy the book to GitHub Pages

## Installing the tutorials package

```r
pak::pak("PPBDS/techne.tutorials")
```

## Building locally

Render the book:

```bash
quarto render book
```
