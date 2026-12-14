# Container image the book renders in: R + every package listed in DESCRIPTION
# + Quarto. Built by .github/workflows/build-image.yml only when the environment
# changes, so the render workflow (render-book.yml) installs nothing per run.
# Adapted from The RBioc Book, https://github.com/seandavi/RBiocBook (CC BY 4.0).
ARG BIOC_VERSION=devel
FROM bioconductor/bioconductor_docker:${BIOC_VERSION}

## Install packages as Linux binaries where they exist: CRAN from Posit's p3m,
## Bioconductor from bioconductor.org's repository for this Bioc version,
## Ubuntu release, architecture and R minor version
COPY docker/Rprofile.site /tmp/Rprofile.site
RUN cat /tmp/Rprofile.site >> "$(R RHOME)/etc/Rprofile.site" && rm /tmp/Rprofile.site

# Install the book's R package dependencies (CRAN + Bioconductor).
# DESCRIPTION Depends: is the single source of truth, kept honest by
# tools/check-deps.R. Version constraints are stripped with regex character
# classes (no backslashes, so this survives every quoting layer).
#
# BiocManager::install() treats a failed *download* as a warning, not an error,
# so a transient mirror hiccup would otherwise leave a package missing while the
# build still exits 0. Retry only the still-missing packages a few times, then
# HARD-FAIL the build if anything is still absent.
COPY DESCRIPTION /tmp/DESCRIPTION
RUN Rscript -e 'options(timeout = 600); \
      deps <- read.dcf("/tmp/DESCRIPTION")[1, "Depends"]; \
      deps <- trimws(gsub("[(].*?[)]", "", strsplit(deps, ",")[[1]])); \
      deps <- deps[deps != "" & deps != "R"]; \
      for (attempt in 1:3) { \
        missing <- setdiff(deps, rownames(installed.packages())); \
        if (!length(missing)) break; \
        message(sprintf("Dependency install attempt %d: %d package(s) remaining", attempt, length(missing))); \
        BiocManager::install(missing, update = FALSE, ask = FALSE, Ncpus = parallel::detectCores()); \
      }; \
      missing <- setdiff(deps, rownames(installed.packages())); \
      if (length(missing)) stop(sprintf("Image build aborted: %d declared package(s) failed to install: %s", length(missing), paste(missing, collapse = ", ")))' \
  && rm /tmp/DESCRIPTION

# Quarto CLI. >= 1.11 renders llms.txt and a Markdown copy of every page.
ARG QUARTO_VERSION=1.11.5
ARG TARGETARCH
RUN curl -fsSL --retry 5 --retry-delay 10 -o /tmp/quarto.deb \
      "https://github.com/quarto-dev/quarto-cli/releases/download/v${QUARTO_VERSION}/quarto-${QUARTO_VERSION}-linux-${TARGETARCH:-amd64}.deb" \
  && apt-get update && apt-get install -y --no-install-recommends /tmp/quarto.deb \
  && rm /tmp/quarto.deb && rm -rf /var/lib/apt/lists/* \
  && quarto --version
