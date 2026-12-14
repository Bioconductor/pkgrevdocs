<!-- badges: start -->
📦 [Repo](https://github.com/Bioconductor/pkgrevdocs)   
📖 [Book](https://contributions.bioconductor.org) [![deployment](https://img.shields.io/github/actions/workflow/status/Bioconductor/pkgrevdocs/render-book.yml?label=Book%20deployment)](https://github.com/Bioconductor/pkgrevdocs/actions/workflows/render-book.yml)  
🐳 [Docker](https://github.com/orgs/Bioconductor/packages/container/package/contributions.bioconductor.org) [![build-image](https://img.shields.io/github/actions/workflow/status/Bioconductor/pkgrevdocs/build-image.yml?label=Docker%20image)](https://github.com/Bioconductor/pkgrevdocs/actions/workflows/build-image.yml)  
<!-- badges: end -->

Bioconductor Packages: Guidelines for Developers and Reviewers
==============================================================

[![Project Status: Active – The project has reached a stable, usable state and is being actively developed.](https://www.repostatus.org/badges/latest/active.svg)](https://www.repostatus.org/#active)

[_Bioconductor_](https://bioconductor.org/)'s guide for package development, maintenance, and peer review.
[Read it here](https://contributions.bioconductor.org).

## Contributing

### Suggestions and updates

This book contains our guidelines for packages contributed to the [_Bioconductor_](https://bioconductor.org/) suite of packages.
These guidelines are always a work in progress - corrections, suggestions and general improvements are welcome as [issue submissions in this repository](https://github.com/Bioconductor/pkgrevdocs/issues/new).
Open discussions are welcome in our [Zulip](https://community-bioc.zulipchat.com/).
You can also suggest changes by editing the Quarto (`.qmd`) files under `pages/` and submitting a [pull request](https://github.com/Bioconductor/pkgrevdocs/pulls).
The "Edit this page" link on each book chapter will take you directly to the relevant file on the GitHub repository to make such changes.
Please target your pull requests to the `devel` branch.

### Technical details

The book is a [Quarto](https://quarto.org/) book, rendered with `quarto render`.

* `index.qmd` is the landing page and `pages/` holds the chapters.
* `_quarto.yml` holds the chapter order and all book, site and format settings; `theme.scss` and `theme-dark.scss` style the light and dark modes.
* `DESCRIPTION` lists the R packages the book needs under `Depends:`; the book is not an R package.
* `docs/` (e.g. the package review checklist) is copied into the deployed site as-is.

Deployment is done via GitHub Actions:

* [`build-image`](https://github.com/Bioconductor/pkgrevdocs/actions/workflows/build-image.yml) builds a Docker image with R, the packages in `DESCRIPTION` and Quarto, and pushes it to the [GitHub Container registry](https://github.com/orgs/Bioconductor/packages/container/package/contributions.bioconductor.org). It runs only when `Dockerfile`, `DESCRIPTION` or `docker/` change on `devel`, or on demand;
* [`render-book`](https://github.com/Bioconductor/pkgrevdocs/actions/workflows/render-book.yml) renders the book in that image. On every push to `devel` it deploys the book to GitHub Pages; for pull requests to `devel`, the rendered book is available as a downloadable `book` artifact of the workflow run.

A chapter that needs a new R package must add it to `Depends:` in `DESCRIPTION`; `Rscript tools/check-deps.R` checks this, and runs before every render.

## Testing locally

Please build the book locally before opening a pull request, and while reviewing one.

### Requirements

* [Quarto](https://quarto.org/docs/get-started/). Version 1.11 or later also renders `llms.txt`, as the deployed book does.
* Python 3, which runs `tools/clean_llms_txt.py` after the render.
* R (>= 4.3) and the book's dependencies, listed in `DESCRIPTION`. From an R console at the root of this repository:

  ```r
  install.packages(c("BiocManager", "remotes"))
  remotes::install_deps(repos = BiocManager::repositories())
  ```

### Preview while editing

From the root of this repository, run:

```sh
quarto preview
```

This renders the book, opens it in your browser and re-renders each page as you save it.
To render the book once without the preview server, run `quarto render`.
The rendered book is written to `_book/`, which git ignores.

### Build the Docker image

To render the book exactly as GitHub Actions does, build the image and render inside it:

```sh
docker build -t pkgrevdocs .
docker run --rm -v "$PWD":/book -w /book pkgrevdocs quarto render
```

## Original sources

This book is based on contents from the following original sources:

- https://bioconductor.org
- https://bioconductor.org/developers/package-guidelines/

The template used for this book is credited to the book _rOpenSci Packages: Development, Maintenance, and Peer Review_:

- https://devguide.ropensci.org/ (deployed book)
- https://github.com/ropensci/dev_guide (source)
