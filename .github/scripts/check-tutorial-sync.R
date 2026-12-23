#!/usr/bin/env Rscript
# check-tutorial-sync.R — verify Rule 0 (1-for-1 ordering) and Rule 1 (image
# superset) between book/ and PPBDS/techne.tutorials.
#
# Usage:
#   Rscript .github/scripts/check-tutorial-sync.R [--strict] [--tutorials-dir PATH]
#
# By default:
#   - Uses ../techne.tutorials if present locally, otherwise queries GitHub
#     (PPBDS/techne.tutorials@main, using GITHUB_PAT / GITHUB_TOKEN if set).
#   - Verifies that every chapter listed in book/_quarto.yml (beyond the front matter,
#     index.qmd and getting-started.qmd)
#     matches a tutorial slug in techne.tutorials and appears in strictly
#     increasing `learnr2: ordering:` order.
#   - Verifies that for every chapter present in book/_quarto.yml, every image
#     referenced in the corresponding tutorial (`images/<file>`) exists at
#     `book/<slug>/images/<file>` and is referenced in `book/<slug>.qmd`.
#   - With `--strict`, also fails if any tutorial in techne.tutorials does not
#     yet have a corresponding chapter in book/_quarto.yml.
#
# Base R + `gh`/`curl` fallback only; requires no external R packages.

args   <- commandArgs(trailingOnly = TRUE)
strict <- "--strict" %in% args

tut_dir <- NULL
dir_idx <- match("--tutorials-dir", args)
if (!is.na(dir_idx) && dir_idx < length(args)) {
  tut_dir <- args[dir_idx + 1L]
} else if (dir.exists("../techne.tutorials/inst/tutorials")) {
  tut_dir <- "../techne.tutorials"
}

# --- Helpers to read tutorial list and files (local or GitHub) ---

read_url_lines <- function(url) {
  headers <- character()
  tok <- Sys.getenv("GH_TOKEN", unset = Sys.getenv("GITHUB_PAT", unset = Sys.getenv("GITHUB_TOKEN", unset = "")))
  if (nzchar(tok)) headers <- c(Authorization = paste("Bearer", tok))
  con <- url(url, headers = headers)
  on.exit(close(con), add = TRUE)
  readLines(con, encoding = "UTF-8", warn = FALSE)
}

get_tutorial_slugs <- function() {
  if (!is.null(tut_dir)) {
    dirs <- list.dirs(file.path(tut_dir, "inst/tutorials"), recursive = FALSE, full.names = FALSE)
    keep <- vapply(dirs, function(d) {
      file.exists(file.path(tut_dir, "inst/tutorials", d, paste0(d, ".qmd")))
    }, logical(1))
    return(sort(dirs[keep]))
  }
  # Query GitHub tree via `gh api` if available, else GitHub REST API
  if (nzchar(Sys.which("gh"))) {
    out <- suppressWarnings(system2(
      "gh",
      c("api", "repos/PPBDS/techne.tutorials/git/trees/main?recursive=1",
        "--jq", ".tree[].path"),
      stdout = TRUE, stderr = FALSE
    ))
    status <- attr(out, "status")
    if (is.null(status) || status == 0L) {
      m <- regmatches(out, regexec("^inst/tutorials/([^/]+)/\\1\\.qmd$", out))
      slugs <- vapply(m, function(x) if (length(x) == 2L) x[2L] else "", character(1))
      return(sort(unique(slugs[nzchar(slugs)])))
    }
  }
  json <- paste(read_url_lines("https://api.github.com/repos/PPBDS/techne.tutorials/git/trees/main?recursive=1"), collapse = "\n")
  hits <- gregexpr('"path"\\s*:\\s*"inst/tutorials/([^/"]+)/([^/"]+)\\.qmd"', json, perl = TRUE)
  raw  <- regmatches(json, hits)[[1]]
  slugs <- sub('^"path"\\s*:\\s*"inst/tutorials/([^/"]+)/.*$', "\\1", raw, perl = TRUE)
  sort(unique(slugs))
}

read_tutorial_qmd <- function(slug) {
  if (!is.null(tut_dir)) {
    p <- file.path(tut_dir, "inst/tutorials", slug, paste0(slug, ".qmd"))
    return(readLines(p, encoding = "UTF-8", warn = FALSE))
  }
  url <- sprintf("https://raw.githubusercontent.com/PPBDS/techne.tutorials/main/inst/tutorials/%s/%s.qmd", slug, slug)
  read_url_lines(url)
}

extract_ordering <- function(lines) {
  # Only inspect YAML frontmatter (first `---` to second `---` on its own line)
  delim <- which(trimws(lines) == "---")
  if (length(delim) < 2L) return(NA_integer_)
  yaml <- lines[(delim[1L] + 1L):(delim[2L] - 1L)]
  hit  <- grep("^\\s*ordering:\\s*[0-9]+\\s*$", yaml, value = TRUE)
  if (length(hit) == 0L) return(NA_integer_)
  as.integer(sub("^\\s*ordering:\\s*([0-9]+)\\s*$", "\\1", hit[1L]))
}

extract_images <- function(lines, prefix = "images/") {
  txt <- paste(lines, collapse = "\n")
  txt <- gsub("(?s)<!--.*?-->", "", txt, perl = TRUE)
  pat <- sprintf("(%s[A-Za-z0-9._/-]+\\.(?:png|jpg|jpeg|gif|svg|webp))",
                 gsub("([.|()\\^{}+$*?]|\\[|\\])", "\\\\\\1", prefix))
  m <- gregexpr(pat, txt, perl = TRUE)
  hits <- regmatches(txt, m)[[1]]
  if (length(hits) == 0L) return(character())
  unique(sub(paste0("^", prefix), "", hits, fixed = FALSE))
}

# --- Parse book/_quarto.yml chapters ---

quarto_yml <- readLines("book/_quarto.yml", encoding = "UTF-8", warn = FALSE)
in_chapters <- FALSE
book_files  <- character()
for (ln in quarto_yml) {
  if (grepl("^\\s*chapters:\\s*$", ln)) {
    in_chapters <- TRUE
    next
  }
  if (in_chapters) {
    if (grepl("^\\s*-\\s+\\S+", ln)) {
      f <- sub("^\\s*-\\s+(\\S+).*$", "\\1", ln)
      book_files <- c(book_files, trimws(f))
    } else if (grepl("^\\S|^\\s{0,2}[A-Za-z0-9_-]+:", ln)) {
      in_chapters <- FALSE
    }
  }
}

# Front matter with no matching tutorial: the Welcome page and the Getting
# Started preface (copied from PPBDS/primer).
front_matter  <- c("index.qmd", "getting-started.qmd")
book_chapters <- setdiff(book_files, front_matter)
book_slugs    <- sub("\\.qmd$", "", book_chapters)

# --- Load tutorial metadata ---

tut_slugs <- tryCatch(get_tutorial_slugs(), error = function(e) {
  message("WARN: Could not reach PPBDS/techne.tutorials (", conditionMessage(e), "); skipping remote sync check.")
  quit(status = 0L)
})

tut_qmds <- setNames(lapply(tut_slugs, read_tutorial_qmd), tut_slugs)
tut_ord  <- vapply(tut_qmds, extract_ordering, integer(1))
ordered_tuts <- tut_slugs[order(tut_ord, tut_slugs, na.last = TRUE)]

errors <- character()

# 1. Check every chapter file exists and matches a known tutorial slug
for (ch in book_chapters) {
  if (!file.exists(file.path("book", ch))) {
    errors <- c(errors, sprintf("Missing chapter file: book/%s", ch))
  }
}

unknown <- setdiff(book_slugs, ordered_tuts)
if (length(unknown) > 0L) {
  errors <- c(errors, sprintf(
    "Chapters in book/_quarto.yml with no matching tutorial in techne.tutorials: %s",
    paste(unknown, collapse = ", ")
  ))
}

# 2. Check ordering matches techne.tutorials `learnr2: ordering`
known_book_slugs <- intersect(book_slugs, ordered_tuts)
if (length(known_book_slugs) > 1L) {
  pos <- match(known_book_slugs, ordered_tuts)
  if (is.unsorted(pos, strictly = TRUE)) {
    expected <- ordered_tuts[sort(unique(pos))]
    errors <- c(errors, sprintf(
      "Chapter order in book/_quarto.yml (%s) does not match techne.tutorials ordering (%s).",
      paste(known_book_slugs, collapse = " -> "),
      paste(expected, collapse = " -> ")
    ))
  }
}

# 3. Check image superset for each chapter present in book/_quarto.yml
for (slug in known_book_slugs) {
  ch_path <- file.path("book", paste0(slug, ".qmd"))
  if (!file.exists(ch_path)) next

  tut_imgs <- extract_images(tut_qmds[[slug]], prefix = "images/")
  if (length(tut_imgs) == 0L) next

  ch_lines <- readLines(ch_path, encoding = "UTF-8", warn = FALSE)
  ch_imgs  <- extract_images(ch_lines, prefix = paste0(slug, "/images/"))

  missing_files <- tut_imgs[!file.exists(file.path("book", slug, "images", tut_imgs))]
  if (length(missing_files) > 0L) {
    errors <- c(errors, sprintf(
      "Chapter '%s': missing tutorial image file(s) under book/%s/images/: %s",
      slug, slug, paste(missing_files, collapse = ", ")
    ))
  }

  unreferenced <- setdiff(tut_imgs, ch_imgs)
  if (length(unreferenced) > 0L) {
    errors <- c(errors, sprintf(
      "Chapter '%s': tutorial image(s) not referenced as '%s/images/<file>' in book/%s.qmd: %s",
      slug, slug, slug, paste(unreferenced, collapse = ", ")
    ))
  }
}

# 4. Optional strict completeness check
missing_chapters <- setdiff(ordered_tuts, book_slugs)
if (strict && length(missing_chapters) > 0L) {
  errors <- c(errors, sprintf(
    "Missing chapters (--strict): %d of %d tutorials not yet in book/_quarto.yml: %s",
    length(missing_chapters), length(ordered_tuts), paste(missing_chapters, collapse = ", ")
  ))
}

if (length(errors) > 0L) {
  cat("TUTORIAL SYNC CHECK FAILED:\n", sep = "")
  cat(paste0("  - ", errors), sep = "\n")
  cat("\n")
  quit(status = 1L)
}

cat(sprintf(
  "tutorial-sync OK: %d/%d chapter(s) in book/_quarto.yml match PPBDS/techne.tutorials order and image coverage.\n",
  length(known_book_slugs), length(ordered_tuts)
))
