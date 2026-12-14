# Copy the canonical brand (inst/brand/) into the Quarto extension.
#
# inst/brand/_brand.yml is the source of truth. The Quarto extension in
# _extensions/ftmbrand/ needs its own copy because `quarto add` installs only
# the _extensions/ folder. Run this after any edit to inst/brand/; the test
# suite fails while the two are out of sync.
#
#   Rscript tools/sync-extension.R

library(fs)

src <- path("inst", "brand")
dest <- path("_extensions", "ftmbrand")

if (!dir_exists(src) || !dir_exists(dest)) {
  cli::cli_abort("Run from the repository root.")
}

file_copy(path(src, "_brand.yml"), path(dest, "brand.yml"), overwrite = TRUE)

# The trademark notice travels with the logos: `quarto add` copies only the
# extension folder into consuming repos, so the repo-root copy wouldn't reach
# them.
file_copy("TRADEMARKS.md", path(dest, "TRADEMARKS.md"), overwrite = TRUE)

# Mirror each asset folder: delete then copy, so files removed from
# inst/brand/ don't linger in the extension. Fonts ship .woff2 (web, listed in
# brand.yml) and .ttf (Typst, which can't read .woff2 and finds fonts by
# scanning the folder, so the .ttf need no brand.yml entry), plus licenses.
mirror <- list(logos = ".", fonts = ".")
for (dir in names(mirror)) {
  if (dir_exists(path(dest, dir))) {
    dir_delete(path(dest, dir))
  }
  dir_create(path(dest, dir))
  files <- dir_ls(path(src, dir), regexp = mirror[[dir]])
  file_copy(files, path(dest, dir, path_file(files)))
}

n_logos <- length(dir_ls(path(dest, "logos")))
n_fonts <- length(dir_ls(path(dest, "fonts")))
cli::cli_bullets(c(
  v = "Synced {.path {src}} -> {.path {dest}}",
  i = "brand.yml, TRADEMARKS.md, {n_logos} logo file{?s}, {n_fonts} font/license file{?s}"
))
