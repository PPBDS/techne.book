# AGENTS.md — techne.book

`techne.book` is the Quarto companion book (<https://ppbds.github.io/techne.book/>) to [`PPBDS/techne.tutorials`](https://github.com/PPBDS/techne.tutorials). The two repositories are kept in sync, with **`techne.tutorials` leading** on sequence, slugs, and baseline content.

## Purpose and audiences

Most students never open this book — they complete the tutorials in `techne.tutorials`, and that is fine. The book exists for two audiences:

1. **Diligent students** who want deeper conceptual background, context, and "why it works this way" detail than a concise interactive tutorial has room to provide.
2. **Struggling students** who get stuck in a tutorial and need a slower, calmer, step-by-step walkthrough where nothing is hidden behind a quiz prompt.

Keep both readers in mind in every paragraph: explain the *why* clearly enough to reward curiosity, and walk through the *how* patiently enough that a confused beginner never feels lost.

---

## Core rules

### Rule 0 — 1-for-1 correspondence, in order

- Tutorials in `PPBDS/techne.tutorials` and chapters in `book/` match **1-for-1, in the exact order** defined by `learnr2: ordering:` in each tutorial's YAML frontmatter.
- **`techne.tutorials` is canonical.** When tutorials are added, reordered, or materially edited in `techne.tutorials`, `techne.book` follows.
- **One exception: the Getting Started preface.** `book/getting-started.qmd` (images in `book/getting-started/images/`) is an unnumbered preface that sits between `index.qmd` and Chapter 1, "Orientation." It has no matching tutorial: it began as a copy of the Getting Started chapter of [`PPBDS/primer`](https://github.com/PPBDS/primer) (`book/getting-started.qmd`), but was rewritten here in December 2026, so do not overwrite it with the Primer's version. Unlike the tutorial chapters, it is itself interactive — it keeps its **learnr2** widgets (`learnr2::student_info()`, `learnr2::question()`, `learnr2::download_answers_button()`) and screenshot/`CP/CR` prompts, so Rules 1–3 below do not apply to it. `check-tutorial-sync.R` treats it, like `index.qmd`, as front matter.
- **Unnumbered chapter filenames.** Chapter files in `book/` use the tutorial's exact slug without a numeric prefix — `book/<slug>.qmd` (for example, `book/orientation.qmd`, `book/workflow.qmd`, `book/terminal-1.qmd`) — matching `inst/tutorials/<slug>/<slug>.qmd` in `techne.tutorials`. Chapter numbering and sequence are controlled solely by the `chapters:` list in `book/_quarto.yml` (with `index.qmd` first as the unnumbered Welcome page, followed by the unnumbered `getting-started.qmd` preface), so reordering a tutorial never renames files or breaks chapter URLs.

Current tutorial sequence from `PPBDS/techne.tutorials`:

| Order | Slug | Chapter / Tutorial Title |
|---:|---|---|
| 1 | `orientation` | Orientation |
| 2 | `workflow` | Workflow |
| 3 | `files` | Files |
| 4 | `code` | Code |
| 5 | `quarto` | Quarto |
| 6 | `publishing` | Publishing |
| 7 | `antigravity` | Antigravity |
| 8 | `analysis-1` | Analysis 1 |
| 9 | `analysis-2` | Analysis 2 |
| 10 | `analysis-3` | Analysis 3 |
| 11 | `terminal-1` | Terminal 1 |
| 12 | `analysis-4` | Analysis 4 |
| 13 | `terminal-2` | Terminal 2 |
| 14 | `terminal-3` | Terminal 3 |
| 15 | `github-1` | GitHub 1 |
| 16 | `analysis-5` | Analysis 5 |
| 17 | `github-2` | GitHub 2 |
| 18 | `dotfiles` | Dotfiles |
| 19 | `github-3` | GitHub 3 |
| 20 | `websites-1` | Websites 1 |
| 21 | `websites-2` | Websites 2 |
| 22 | `devcontainers` | Devcontainers |
| 23 | `our-codespace-starter` | Our Codespace Starter |
| 24 | `docker` | The Devcontainer Dockerfile |
| 25 | `your-starter` | Your Starter |
| 26 | `openrouter` | OpenRouter |
| 27 | `models` | Models And Money |

- **`.tutorial-sync`** at the top level of this repo holds the full hash of the `techne.tutorials` commit the book last matched. Start an update from the tutorials' diff since that commit, and write the new hash when the update is done.
- **Analysis 1 through 5 are data analyses**, not mechanics. Their chapters build the tutorial's graphics live. They read the data from the tutorials repo when the book renders (`inst/tutorials/analysis-N/data/`), so no copy of the data is kept here. They are the only chapters that mention *R for Data Science*.

### Rule 1 — Every chapter is a strict superset of its tutorial

- **Every image** in `inst/tutorials/<slug>/images/` must be copied into `book/<slug>/images/` and included in `book/<slug>.qmd`.
  - *Path note:* Because chapters live at `book/<slug>.qmd` (directly inside `book/`), image paths in a chapter are `<slug>/images/<file>` — whereas in the tutorial (`inst/tutorials/<slug>/<slug>.qmd`) they are `images/<file>`. Chapters may also include *additional* diagrams or screenshots beyond those in the tutorial.
- **Every piece of factual and procedural information** in the tutorial — every command, shortcut, UI element, file, setting, gotcha, and knowledge drop — must appear in the chapter. Nothing taught or mentioned in the tutorial may be omitted from the chapter.
- **Automated drift check:** `.github/scripts/check-tutorial-sync.R` checks `book/_quarto.yml` ordering and verifies that every image used in a tutorial exists in `book/<slug>/images/` and is referenced in `book/<slug>.qmd`. Run `Rscript .github/scripts/check-tutorial-sync.R` locally whenever adding or updating chapters (pass `--strict` to also flag tutorials that do not yet have chapters). The script does not notice an image whose *contents* changed under the same name, so compare the bytes of every image too.

### Rule 2 — Slower pace, deeper background, trivialized tutorial

- A chapter has **substantially more explanation** than its matching tutorial, presented at an unhurried pace with richer conceptual background (for example: what a shell actually is vs. a terminal emulator, how Git stores snapshots vs. what GitHub hosts, why `QMD World` and `R World` run in separate processes, how container layers and image digests work, what happens over HTTP when an AI agent calls a model).
- **The litmus test:** Any student who carefully reads the chapter first should find completing the corresponding tutorial **almost trivial**, because every concept, command, screen, and pitfall they encounter in the tutorial has already been demystified in plain English.

### Rule 3 — Explanatory prose, never questions; visible code, AI prompts, and results

- **Walk through every exercise, but never as a question.** Follow the tutorial's progression through every section and exercise, turning imperatives and quiz prompts into clear narrative explanations and demonstrations.
- **Strip tutorial-only mechanics.** Chapters are prose Quarto documents, not `learnr2` tutorials:
  - Omit `## Information`, `## Download answers`, `learnr2::student_info()`, `learnr2::question()`, and `learnr2::download_answers_button()`.
  - Omit `### Exercise N` headings and bare `###` progressive-reveal dividers. Keep the tutorial's `##` section structure (adding descriptive `###` subheadings where helpful for readability).
  - Never include submission instructions (`CP/CR`, `show_file()`, "paste a screenshot of…", "record yourself describing…", "how many minutes did this take?"). Instead, directly show and explain the command/file/screen the student would have produced.
- **Unfolded code (`code-fold: false`).** Unlike `PPBDS/primer`, code blocks in `techne.book` are **shown unfolded by default** because understanding what the commands, config files, and R scripts do is central to the book.
- **AI-constructed scripts, plots, and websites.** Whenever a tutorial has the student prompt an AI assistant (GitHub Copilot, `agy`, `aider`, etc.) to write R code, build a graphic, refactor an analysis, or assemble a Quarto website:
  1. State the goal and show a representative prompt the student might give the AI (in a ```` ```default ```` block).
  2. Show the complete resulting code or files (executing `{r}` chunks live in Quarto where practical so real plots and outputs render directly on the page; when a multi-file artifact like a full Quarto website cannot execute inline as a single chunk, show the exact files and rendered output).
  3. Explain at a high level what each part of the code or configuration is doing and *why* it is structured that way, so the student learns to read and verify AI-generated work rather than treating it as magic.

---

## Shared conventions with `techne.tutorials`

To keep both repos seamless for students switching between a chapter and its tutorial, follow the exact terminology and formatting rules established in [`PPBDS/techne.tutorials/AGENTS.md`](https://github.com/PPBDS/techne.tutorials/blob/main/AGENTS.md):

1. **Terminal terminology:**
   - **Panel** — the bottom region of VS Code holding Problems, Output, Terminal, and Ports. Never "Terminal panel."
   - **the Terminal** — the Terminal view inside the Panel.
   - **terminal** (lowercase) — a single interactive session, selected by its **tab** on the right side of the Panel.
   - **bash Terminal** / **R Terminal** — always name *which* terminal a command runs in ("In the bash Terminal, run `ls`"), never bare "In the Terminal, run…".
2. **Short bash prompt in transcripts:**
   - Example transcripts in `codespace-starter` and student work repos always use `<dir> $ ` (for example, `codespace-starter $ pwd`, `workflow $ ls`, `~ $ ` in `/home/codespace`), never GitHub's stock `@user ➜ /workspaces/... $` prompt (except in the Devcontainers chapter when touring stock Jupyter/Blank templates).
3. **Repo names match tutorial titles:**
   - Starting with "Workflow," each tutorial uses a dedicated repo named after the tutorial title in lowercase kebab-case (`workflow`, `terminal-1`, `our-codespace-starter`, etc.), created via `connect-repo <name>` (or `gh repo create` in "GitHub 2" and after "Dotfiles"). Chapters must use the exact same repo names, paths (`/workspaces/<name>`), and prompts (`<name> $`) as their matching tutorials.
4. **Every code fence names its language:**
   - Use ```` ```bash ```` (or ```` ```{.bash filename="bash Terminal"} ````), ```` ```r ````, ```` ```yaml ````, ```` ```json ````, ```` ```dockerfile ````, ```` ```markdown ```` for code and files.
   - Use ```` ```default ```` for AI prompts, commit messages, `.gitignore` entries, and plain text to type.
   - Use ```` ```{.output} ```` for terminal transcripts, command responses, and error messages. Never leave a bare ```` ``` ```` fence.
   - Inside executable `{r}` chunks, always put options on `#| key: value` lines (`#| label:`, `#| echo:`, `#| message: false`), never inline in `{r ...}`.
5. **Prose references and forbidden legacy names:**
   - Refer to tutorials and chapters by **title** ("the Quarto chapter", "GitHub 1"), never by directory slug (`github-1`), except in file paths, URLs, or `run_tutorial()` calls.
   - Never mention `learnr` or `tutorial.helpers` anywhere in prose or examples (only **learnr2** exists for students, aside from the literal Dockerfile excerpt in "The Devcontainer Dockerfile" if present upstream).
   - Format R package names in bold (**tidyverse**, **ellmer**, **learnr2**) — linked on first mention in a chapter — and function names in code font with parentheses (`read_csv()`, `ggplot()`). Use sentence case for `##` and `###` section headings (while Chapter `#` titles match the tutorial titles).

---

## Building, checking, and publishing

- **Render the book locally:**
  ```bash
  quarto render book
  ```
  Output writes to `book/docs/` (gitignored on `main`).
- **R dependencies:** Any R package used by an executable `{r}` chunk in `book/` must be added to `Imports:` (and `Remotes:` if on GitHub) in `book/DESCRIPTION` so GitHub Actions installs it before rendering.
- **Check sync with `techne.tutorials`:**
  ```bash
  Rscript .github/scripts/check-tutorial-sync.R
  ```
  Reads from `../techne.tutorials` when checked out as a sibling directory, or fetches from `PPBDS/techne.tutorials` on GitHub (`main`) otherwise.
- **Deployment:** Pushing to `main` triggers `.github/workflows/publish.yaml`, which runs the sync check, installs R dependencies from `book/DESCRIPTION`, renders `book/`, and deploys `book/docs/` to the `gh-pages` branch served at <https://ppbds.github.io/techne.book/>.
