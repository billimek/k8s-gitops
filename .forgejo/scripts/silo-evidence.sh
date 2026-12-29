#!/usr/bin/env bash
# Write upstream evidence for a silo release bump to stdout, and leave a blobless
# clone of the upstream repo behind for follow-up reads.
#
# Usage: silo-evidence.sh OLD_VERSION NEW_VERSION
#
# Optional env:
#   SILO_CLONE_DIR - clone location (default: silo-upstream.git)
#   GH_TOKEN       - github.com token for reading release notes

set -euo pipefail
export LC_ALL=C

old_version="${1:?old version required}"
new_version="${2:?new version required}"
clone="${SILO_CLONE_DIR:-silo-upstream.git}"
image="silo-server/silo-server"
upstream="https://github.com/Silo-Server/silo-server"
section_limit=60000

token="$(curl -fsS "https://ghcr.io/token?scope=repository:${image}:pull" | jq -r .token)"

registry() {
  curl -fsSL -H "Authorization: Bearer $token" \
    -H 'Accept: application/vnd.oci.image.index.v1+json, application/vnd.oci.image.manifest.v1+json' \
    "https://ghcr.io/v2/${image}/$1"
}

revision_of() {
  local manifest config
  manifest="$(registry "manifests/$1" | jq -r '[.manifests[] | select(.platform.architecture=="amd64")][0].digest')"
  config="$(registry "manifests/${manifest}" | jq -r .config.digest)"
  registry "blobs/${config}" | jq -er '.config.Labels["org.opencontainers.image.revision"]'
}

old="$(revision_of "$old_version")"
new="$(revision_of "$new_version")"

[[ -d "$clone" ]] || git clone --quiet --bare --filter=blob:none "${upstream}.git" "$clone"
g() { git --git-dir="$clone" "$@"; }

# Cuts a section at section_limit bytes and says so.
capped() {
  local tmp size
  tmp="$(mktemp)"
  cat > "$tmp"
  size="$(wc -c < "$tmp")"
  if [[ "$size" -eq 0 ]]; then
    echo "(no changes)"
  else
    head -c "$section_limit" "$tmp"
    if [[ "$size" -gt "$section_limit" ]]; then
      printf '\n\n**TRUNCATED** at %s of %s bytes. Read the rest from %s.\n' "$section_limit" "$size" "$clone"
    fi
  fi
  rm -f "$tmp"
}

# git grep fetches missing blobs one at a time, so fetch them in batches with diff.
empty_tree="$(g hash-object -t tree /dev/null)"
g diff --no-renames --stat "$empty_tree" "$new" -- '*.go' > /dev/null
g diff --no-renames --stat "$old" "$new" -- '*.go' > /dev/null

env_names() {
  { g grep -hoE '"(SILO|NODE|CORE|JF|REDIS|DATABASE)_[A-Z0-9_]+"|(Getenv|LookupEnv)\("[A-Z0-9_]+"' "$1" -- '*.go' ':!*_test.go' || [[ $? -eq 1 ]]; } \
    | grep -oE '"[A-Z0-9_]+"' | tr -d '"' | grep -v '^SILO_TEST_' | sort -u
}

fenced_diff() {
  echo '```diff'
  g diff "$old" "$new" -- "$@" | capped
  echo '```'
}

# Bodies of every release after old_version up to and including new_version.
release_notes() {
  curl -fsSL ${GH_TOKEN:+-H "Authorization: Bearer $GH_TOKEN"} \
    "https://api.github.com/repos/${image}/releases?per_page=100" \
    | jq -r --arg old "$old_version" --arg new "$new_version" '
        def ver: ltrimstr("v") | split(".") | map(tonumber);
        [.[] | select(.draft | not) | select(.tag_name | test("^v[0-9]+[.][0-9]+[.][0-9]+$"))
             | select((.tag_name | ver) > ($old | ver) and (.tag_name | ver) <= ($new | ver))]
        | sort_by(.tag_name | ver)[]
        | "### \(.tag_name)\n\n\(.body // "")\n"'
}

migration_paths=(migrations 'internal/database/*migrat*.go' ':!*_test.go')

echo "# Silo upstream evidence: v${old_version} -> v${new_version}"
echo
echo "Revisions: ${old} -> ${new}"
echo "Compare: ${upstream}/compare/${old}...${new}"
echo "Commits: $(g rev-list --count "${old}..${new}")"
g merge-base --is-ancestor "$old" "$new" || echo "WARNING: the old revision is not an ancestor of the new one."

echo
echo "## Release notes"
echo
if notes="$(release_notes)"; then
  printf '%s' "$notes" | capped
else
  echo "(could not be fetched)"
fi

echo
echo "## Breaking-change commits"
echo
g log -E --grep='^[a-z]+(\([^)]*\))?!:' --grep='^BREAKING CHANGE' --format='### %h %s%n%n%b' "${old}..${new}" | capped

echo
echo "## Migrations"
echo
g diff --name-status "$old" "$new" -- "${migration_paths[@]}" | capped
echo
while IFS=$'\t' read -r status path; do
  [[ -n "$path" ]] || continue
  echo "### ${status} ${path}"
  echo '```'
  case "$status" in
    A) g show "${new}:${path}" | awk '/^-- \+goose Down/{exit} {print}' ;;
    *) g diff "$old" "$new" -- "$path" ;;
  esac
  echo '```'
done < <(g diff --name-status --no-renames "$old" "$new" -- "${migration_paths[@]}") | capped

echo
echo "## Env var names"
echo
echo "Added:"
comm -13 <(env_names "$old") <(env_names "$new") | sed 's/^/- /'
echo
echo "Removed:"
comm -23 <(env_names "$old") <(env_names "$new") | sed 's/^/- /'

echo
echo "## Config code (env settings and bootstrap)"
echo
fenced_diff internal/config/env_settings.go internal/config/bootstrap.go internal/config/config.go
echo
echo "Other changed config files:"
g diff --name-only "$old" "$new" -- internal/config ':!*_test.go' ':!internal/config/env_settings.go' \
  ':!internal/config/bootstrap.go' ':!internal/config/config.go' | sed 's/^/- /'

echo
echo "## Deployment files and upgrade docs"
echo
fenced_diff .env.example 'docker-compose*.yml' 'docs/update*' 'docs/upgrad*' 'docs/migrat*'

echo
echo "## Image (FFmpeg and GPU stack)"
echo
fenced_diff Dockerfile 'scripts/configure-intel*'

echo
echo "## All commit subjects"
echo
g log --format='- %h %s' "${old}..${new}" | capped
