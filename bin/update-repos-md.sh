#!/usr/bin/env bash

##### Overview
#
# Regenerates the repository table in REPOS.md from repositories.csv.
# Only the lines between the BEGIN/END GENERATED REPOSITORY TABLE markers are replaced.
#
# Usage
#
#   bin/update-repos-md.sh          update REPOS.md
#   bin/update-repos-md.sh --check  exit non-zero if REPOS.md is out of date (for CI)
#
# Set REPOSITORY_INVENTORY or REPOS_MD to use other files.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=utils/repositories.sh
. "$SCRIPT_DIR/utils/repositories.sh"
REPOS_MD="${REPOS_MD:-$SCRIPT_DIR/../REPOS.md}"

BEGIN_MARKER="<!-- BEGIN GENERATED REPOSITORY TABLE: edit repositories.csv and run bin/update-repos-md.sh -->"
END_MARKER="<!-- END GENERATED REPOSITORY TABLE -->"

check=false
case "${1:-}" in
  "") ;;
  --check) check=true ;;
  *)
    echo "Usage: $0 [--check]" >&2
    exit 1
    ;;
esac

if [ ! -f "$REPOS_MD" ]; then
  echo "$REPOS_MD not found" >&2
  exit 1
fi

begin_count="$(grep -cxF -- "$BEGIN_MARKER" "$REPOS_MD" || true)"
end_count="$(grep -cxF -- "$END_MARKER" "$REPOS_MD" || true)"
if [ "$begin_count" != 1 ] || [ "$end_count" != 1 ]; then
  echo "$REPOS_MD must contain each generated table marker exactly once on its own line" >&2
  exit 1
fi

rows="$(repositories_columns name category archived publicly_visible)"

table="$(awk -F, '
  function title(text) { return toupper(substr(text, 1, 1)) substr(text, 2) }
  BEGIN {
    github = "https://github.com/ministryofjustice/"
    badge = "https://github-community.service.justice.gov.uk/repository-standards/api/"
    standard = "https://github-community.service.justice.gov.uk/repository-standards/technical-standard/repositories/"
    details = "https://github-community.cloud-platform.service.justice.gov.uk/repository-standards/technical-standard/repositories/"
    component = "https://developer-portal.hmpps.service.justice.gov.uk/components/"
    print "| **Repo** | **Public** | **Compliant** | **Compliance Details** | **Component Details** |"
    print "| --- | --- | --- | --- | --- |"
  }
  NF == 0 { next }
  {
    name = $1; category = $2; archived = $3; public = ($4 == "true") ? "Yes" : "No"
    if (category != current) {
      if (category in shown) {
        print "repositories in category " category " must be listed together in the CSV" > "/dev/stderr"
        exit 1
      }
      print "| **" title(category) "** |  |  |  |  |"
      shown[category] = 1
      current = category
    }
    repo = "[" name "](" github name ")"
    if (archived == "true") {
      print "| " repo " | " public " | N/A | N/A | N/A |"
    } else {
      compliant = (public == "Yes") \
        ? "[![MOJ Repository Compliance Badge](" badge name "/badge)](" standard name ")" \
        : "check compliance details"
      print "| " repo " | " public " | " compliant \
        " | [compliance details](" details name ")" \
        " | [component details](" component name ") |"
    }
  }
' <<< "$rows")"

generated="$(mktemp)"
trap 'rm -f "$generated"' EXIT

TABLE="$table" awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" '
  $0 == begin { print; print ENVIRON["TABLE"]; skipping = 1; next }
  $0 == end { skipping = 0 }
  !skipping { print }
' "$REPOS_MD" > "$generated"

if [ "$check" = true ]; then
  if ! diff -u "$REPOS_MD" "$generated"; then
    echo "REPOS.md is out of date. Run bin/update-repos-md.sh and commit the result." >&2
    exit 1
  fi
  echo "REPOS.md is up to date."
else
  cat "$generated" > "$REPOS_MD"
  echo "Updated $REPOS_MD"
fi
