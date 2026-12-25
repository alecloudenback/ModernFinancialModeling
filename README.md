# Modern Financial Modeling: Concepts and Applications for Actuaries and Other Financial Professionals

## Rendering the Book

### Setup

1. [Install Quarto and the VS Code Extension](https://quarto.org/docs/get-started/)
2. You need to [install additional prerequisites](https://quarto.org/docs/output-formats/pdf-basics.html#prerequisites) to render to PDF.
3. You need https://wiki.gnome.org/Projects/LibRsvg to render SVGs in PDF. On Mac, this is available via Homebrew: `brew install librsvg`.
4. To render the PDF with fonts that include unicode characters (e.g. `ϵ`), you need to install the fonts from here: https://mirrors.mit.edu/CTAN/fonts/tex-gyre.zip

#### Preview

`quarto preview` will open the HTML version in browser and automatically update as you make changes.

#### Render

`quarto render` will render the book to HTML and PDF in the `_book` directory.

#### Print editions

`_scripts/build-print.sh` builds the interior PDFs for both print editions and checks each one against its cover:

| Edition | Profile | Interior | Cover |
|---|---|---|---|
| Regular | `_quarto-regular.yml` (default) | `_print/Modern-Financial-Modeling.pdf` | `images/cover-executive.pdf` |
| Deluxe ("Special Edition") | `_quarto-deluxe.yml` | `_print/Modern-Financial-Modeling-Special-Edition.pdf` | `images/cover-executive-se.pdf` |

The ISBN and edition label live in the two profile files. The rest of the PDF copyright page is shared, in `_copyright-page.tex`. (`copyright.qmd` is only used for the website.) The copyright page names the version it was built from (`_extensions/source-version.lua` reads it from git), so no text needs a version bump.

#### Releasing a new version

A release that goes to print as an updated printing gets a minor version bump (v1.1.0, v1.2.0, …).

1. Merge everything for the release into `main`, then `git switch main && git pull`.
2. Run `_scripts/release.sh vX.Y.Z`. It refuses to run unless `main` is clean and matches GitHub. It tags `main`, builds both print PDFs, checks them against their covers and the new version, pushes the tag, and creates the GitHub release with generated notes and both PDFs attached.
3. Publish the site from the same commit: `QUARTO_PYTHON=$PWD/.venv/bin/python JULIAUP_CHANNEL=1.12 quarto render`, then `quarto publish gh-pages --no-render`.
4. For a new print run, upload the two `_print/` PDFs to their Lulu listings, and check that each cover's spine width still fits the page count.


## Code Environments

Each chapter should stand alone as it's own `.qmd` file. This allows us to render each chapter individually, and also to render the entire book. For dependencies, create a folder in the `env` folder to correspond to a single chanpter, and at the start of the file activate the environment (use the REPL to create/edit the environment to avoid running package operations on each quarto preview/render).