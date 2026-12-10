# Install or update the R packages a GitLab validation job needs, and the
# system libraries they depend on (pak does both).
#
# Usage: Rscript install-deps.R <pak-spec>...
# EXTRA_PACKAGES, EXTRA_REPOSITORIES: newline-separated extra pak specs and
# package repositories.

env_lines <- function(name) {
  lines <- strsplit(Sys.getenv(name), "\n", fixed = TRUE)[[1]]
  lines[nzchar(lines)]
}

pkgs <- unique(c(commandArgs(trailingOnly = TRUE), env_lines("EXTRA_PACKAGES")))

# Posit Package Manager serves Linux binaries for these distributions.
os_codename <- function() {
  if (!file.exists("/etc/os-release")) {
    return(NA)
  }
  line <- grep("^VERSION_CODENAME=", readLines("/etc/os-release", warn = FALSE), value = TRUE)
  gsub('^VERSION_CODENAME=|"', "", line[1])
}
codename <- os_codename()
cran <- if (codename %in% c("focal", "jammy", "noble", "bullseye", "bookworm", "trixie")) {
  paste0("https://p3m.dev/cran/__linux__/", codename, "/latest")
} else {
  "https://cloud.r-project.org"
}

extra_repos <- env_lines("EXTRA_REPOSITORIES")
names(extra_repos) <- sprintf("EXTRA_%d", seq_along(extra_repos))
options(repos = c(extra_repos, CRAN = cran))

if (!requireNamespace("pak", quietly = TRUE)) install.packages("pak")

# Upgrading keeps a cached library on the latest releases, as GitHub's
# setup-r-dependencies does; packages already current are left alone. pak also
# installs the system libraries every package needs, including ones restored
# from the cache.
pak::pak(pkgs, upgrade = TRUE)
