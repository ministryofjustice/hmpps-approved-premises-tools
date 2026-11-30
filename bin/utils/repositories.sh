#!/usr/bin/env bash
#
# Helpers for reading repositories.csv, the shared repository inventory.
# Source this file, then call the functions below. Each validates the whole inventory
# and writes "Cannot read repository inventory: ..." to stderr and returns non-zero if it is malformed.
#
# Values must not contain commas or quotes; repository names and true/false flags never do.

# Set REPOSITORY_INVENTORY before sourcing to read another file.
REPOSITORY_INVENTORY="${REPOSITORY_INVENTORY:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/repositories.csv}"

# Validates the inventory, without printing anything on success.
#
# $1 inventory file (defaults to the repository's repositories.csv)
validate_repositories() {
  _read_repositories "${1:-$REPOSITORY_INVENTORY}" "" "" ""
}

# Prints the names of repositories whose column has the given value, in inventory order.
#
# $1 column name, e.g. include_in_copilot_workspace
# $2 value to match, e.g. true
# $3 inventory file (defaults to the repository's repositories.csv)
repositories_where() {
  if [ -z "${1:-}" ]; then
    echo "repositories_where: a column name is required" >&2
    return 1
  fi
  _read_repositories "${3:-$REPOSITORY_INVENTORY}" "$1" "${2:-}" "name"
}

# Prints the given columns of every repository, comma-separated, in inventory order.
#
# $@ column names, e.g. name category
repositories_columns() {
  if [ "$#" -eq 0 ]; then
    echo "repositories_columns: at least one column name is required" >&2
    return 1
  fi
  local columns
  columns="$(IFS=,; echo "$*")"
  _read_repositories "$REPOSITORY_INVENTORY" "" "" "$columns"
}

_read_repositories() {
  local inventory="$1"
  if [ ! -f "$inventory" ]; then
    echo "Cannot read repository inventory: $inventory not found" >&2
    return 1
  fi

  awk -F, -v filter_column="$2" -v filter_value="$3" -v output_columns="$4" '
    function fail(message) {
      print "Cannot read repository inventory: " message > "/dev/stderr"
      failed = 1
      exit 1
    }
    BEGIN {
      boolean["archived"] = 1
      boolean["include_in_copilot_workspace"] = 1
      boolean["publicly_visible"] = 1
      output_count = split(output_columns, output, ",")
    }
    { sub(/\r$/, "") }
    NR == 1 {
      for (i = 1; i <= NF; i++) {
        if ($i in col) fail("duplicate CSV header " $i)
        col[$i] = i
      }
      if (!("name" in col)) fail("CSV must contain a name header")
      if (filter_column != "" && !(filter_column in col)) fail("CSV must contain the " filter_column " header")
      for (i = 1; i <= output_count; i++)
        if (!(output[i] in col)) fail("CSV must contain the " output[i] " header")
      fields = NF
      next
    }
    NF == 0 { next }
    {
      if (NF != fields) fail("wrong number of fields at line " NR)
      name = $col["name"]
      if (name !~ /^[A-Za-z0-9_][A-Za-z0-9_.-]*$/) fail("invalid repository name at line " NR)
      if (name in seen) fail("duplicate repository " name " at line " NR)
      for (column in boolean) {
        if ((column in col) && $col[column] != "true" && $col[column] != "false")
          fail("invalid " column " value for " name " at line " NR)
      }
      seen[name] = 1
      if (output_count == 0 || (filter_column != "" && $col[filter_column] != filter_value)) next
      row = $col[output[1]]
      for (i = 2; i <= output_count; i++) row = row "," $col[output[i]]
      selected[++count] = row
    }
    END {
      if (failed) exit 1
      if (NR == 0) fail("file is empty")
      for (i = 1; i <= count; i++) print selected[i]
    }
  ' "$inventory"
}
