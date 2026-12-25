#!/usr/bin/env bash
# Build the interior PDFs for both print editions into _print/, then check that
# each interior's ISBN and "Special Edition" label match its cover.
# Usage: _scripts/build-print.sh [--check]   (--check skips rendering)
set -euo pipefail
cd "$(dirname "$0")/.."

# parallelization.qmd uses the Jupyter engine; chapter Manifests are Julia 1.12
export QUARTO_PYTHON="${QUARTO_PYTHON:-$PWD/.venv/bin/python}"
export JULIAUP_CHANNEL="${JULIAUP_CHANNEL:-1.12}"

build() { # profile, output name
  quarto render --profile "$1" --to pdf --output-dir "_print/$1"
  cp "_print/$1/Modern-Financial-Modeling.pdf" "_print/$2"
}

check() { # interior, cover
  local front cover isbn barcode source label=no cover_label=no
  front=$(pdftotext -l 4 "$1" - | tr '\n' ' ')
  cover=$(pdftotext -layout "$2" -)
  isbn=$(grep -oE 'ISBN [0-9-]+' <<<"$front" | tr -cd '0-9\n' || true)
  source=$(grep -oE 'produced from (version [0-9.]+|commit [0-9a-f]+( plus uncommitted changes)?)' <<<"$front" || true)
  barcode=$(grep -oE '9 +78[0-9]{4} +[0-9]{6}' <<<"$cover" | tr -d ' ' || true)
  if grep -q 'Special Edition' <<<"$front"; then label=yes; fi
  if grep -q 'Special Edition' <<<"$cover"; then cover_label=yes; fi

  if [[ -z "$isbn" || "$isbn" != "$barcode" || "$label" != "$cover_label" ]]; then
    echo "MISMATCH $1 vs $2" >&2
    echo "  ISBN: interior '$isbn', cover '$barcode'" >&2
    echo "  Special Edition label: interior $label, cover $cover_label" >&2
    return 1
  fi
  echo "OK $1: ISBN $isbn, Special Edition label: $label, $(pdfinfo "$1" | awk '/^Pages/{print $2}') pages, ${source:-no source version found}"
}

if [[ "${1:-}" != "--check" ]]; then
  build regular Modern-Financial-Modeling.pdf
  build deluxe Modern-Financial-Modeling-Special-Edition.pdf
fi

status=0
check _print/Modern-Financial-Modeling.pdf images/cover-executive.pdf || status=1
check _print/Modern-Financial-Modeling-Special-Edition.pdf images/cover-executive-se.pdf || status=1
exit $status
