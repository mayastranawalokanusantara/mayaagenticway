#!/usr/bin/env bash
set -euo pipefail

umask 022

REPO_SLUG="${MAYAAGENTICWAY_REPO_SLUG:-mayastranawalokanusantara/mayaagenticway}"
REF="${MAYAAGENTICWAY_REF:-main}"
ARCHIVE_URL="${MAYAAGENTICWAY_ARCHIVE_URL:-https://github.com/${REPO_SLUG}/archive/refs/heads/${REF}.tar.gz}"
if [[ -z "${MAYAAGENTICWAY_HOME:-}" && -z "${XDG_DATA_HOME:-}" && -z "${HOME:-}" ]]; then
  printf '[x] Could not resolve a home directory. Set MAYAAGENTICWAY_HOME.\n' >&2
  exit 1
fi
DEFAULT_TARGET="${XDG_DATA_HOME:-${HOME}/.local/share}/mayaagenticway"
TARGET="${MAYAAGENTICWAY_HOME:-${DEFAULT_TARGET}}"

SOURCE_DIR=""
STAGE_DIR=""
BACKUP_DIR=""
TEMP_DIR=""

info() { printf '[*] %s\n' "$1"; }
ok() { printf '[OK] %s\n' "$1"; }
warn() { printf '[!] %s\n' "$1"; }
die() {
  printf '[x] %s\n' "$1" >&2
  exit 1
}

cleanup() {
  if [[ -n "${STAGE_DIR}" && -d "${STAGE_DIR}" ]]; then
    rm -rf "${STAGE_DIR}"
  fi
  if [[ -n "${BACKUP_DIR}" && -d "${BACKUP_DIR}" && ! -e "${TARGET}" ]]; then
    mv "${BACKUP_DIR}" "${TARGET}" 2>/dev/null || true
  fi
  if [[ -n "${TEMP_DIR}" && -d "${TEMP_DIR}" ]]; then
    rm -rf "${TEMP_DIR}"
  fi
}
trap cleanup EXIT

usage() {
  cat <<'EOF'
Usage: install.sh [--help]

Installs the Mayaagenticway rules bundle for the current user.

Environment:
  MAYAAGENTICWAY_HOME         Target directory. Defaults to the XDG data home.
  MAYAAGENTICWAY_SOURCE       Local checkout to install instead of downloading.
  MAYAAGENTICWAY_REPO_SLUG    GitHub repository. Defaults to the official repo.
  MAYAAGENTICWAY_REF          Branch to download. Defaults to main.
  MAYAAGENTICWAY_ARCHIVE_URL  Full archive URL override.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --help | -h)
      usage
      exit 0
      ;;
    *)
      die "Unknown argument: $1"
      ;;
  esac
done

[[ "${EUID}" -ne 0 ]] || die "Run this installer as your normal user, not root."
[[ -n "${TARGET}" ]] || die "Could not resolve an install target. Set MAYAAGENTICWAY_HOME."
[[ "${TARGET}" == /* ]] || die "The install target must be an absolute path: ${TARGET}"
[[ "${TARGET}" != "/" ]] || die "Refusing to install into the filesystem root."
[[ "${TARGET}" != "${HOME:-}" ]] || die "Refusing to replace the home directory."

is_bundle() {
  local path="$1"
  [[ -f "${path}/AGENTS.md" ]] || return 1
  [[ -d "${path}/skills" ]] || return 1
  local count=0
  local skill_file
  for skill_file in "${path}"/skills/*/SKILL.md; do
    [[ -f "${skill_file}" ]] || continue
    count=$((count + 1))
  done
  [[ "${count}" -gt 0 ]]
}

find_local_source() {
  local candidate=""
  if [[ -n "${MAYAAGENTICWAY_SOURCE:-}" ]]; then
    candidate="${MAYAAGENTICWAY_SOURCE}"
  elif [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
    candidate="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  fi
  if [[ -n "${candidate}" ]] && is_bundle "${candidate}"; then
    printf '%s\n' "${candidate}"
    return 0
  fi
  return 1
}

download_source() {
  command -v curl >/dev/null 2>&1 || die "curl is required for a remote install."
  command -v tar >/dev/null 2>&1 || die "tar is required for a remote install."

  TEMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/mayaagenticway.XXXXXX")"
  local archive="${TEMP_DIR}/bundle.tar.gz"
  local source="${TEMP_DIR}/source"

  info "Downloading ${ARCHIVE_URL}" >&2
  curl -fsSL "${ARCHIVE_URL}" -o "${archive}" || die "Download failed. Set MAYAAGENTICWAY_ARCHIVE_URL or use a local checkout."
  mkdir -p "${source}"
  tar -xzf "${archive}" -C "${source}" --strip-components=1 || die "The downloaded archive is not readable."
  is_bundle "${source}" || die "The downloaded archive is missing AGENTS.md or skills."
  printf '%s\n' "${source}"
}

verify_stage() {
  local stage="$1"
  [[ -s "${stage}/AGENTS.md" ]] || die "AGENTS.md is missing or empty."
  [[ -d "${stage}/skills" ]] || die "The skills directory is missing."

  local count=0
  local skill_file
  for skill_file in "${stage}"/skills/*/SKILL.md; do
    [[ -f "${skill_file}" ]] || continue
    grep -q '^---$' "${skill_file}" || die "Missing frontmatter: ${skill_file}"
    grep -q '^name:[[:space:]]*[^[:space:]]' "${skill_file}" || die "Missing name: ${skill_file}"
    grep -q '^description:[[:space:]]*[^[:space:]]' "${skill_file}" || die "Missing description: ${skill_file}"
    count=$((count + 1))
  done
  [[ "${count}" -gt 0 ]] || die "No skills were found in the source bundle."
  printf '%s\n' "${count}"
}

install_bundle() {
  local source="$1"
  local skill_count
  skill_count="$(verify_stage "${source}")"

  local parent
  parent="$(dirname "${TARGET}")"
  mkdir -p "${parent}" || die "Could not create ${parent}."

  STAGE_DIR="$(mktemp -d "${parent}/.mayaagenticway.XXXXXX")" || die "Could not create a staging directory."
  cp "${source}/AGENTS.md" "${STAGE_DIR}/AGENTS.md" || die "Could not copy AGENTS.md."
  cp -R "${source}/skills" "${STAGE_DIR}/skills" || die "Could not copy skills."
  if [[ -f "${source}/README.md" ]]; then
    cp "${source}/README.md" "${STAGE_DIR}/README.md"
  fi
  if [[ -f "${source}/LICENSE" ]]; then
    cp "${source}/LICENSE" "${STAGE_DIR}/LICENSE"
  fi

  find "${STAGE_DIR}" -type d -exec chmod 755 {} + 2>/dev/null || true
  find "${STAGE_DIR}" -type f -exec chmod 644 {} + 2>/dev/null || true

  if [[ -e "${TARGET}" || -L "${TARGET}" ]]; then
    BACKUP_DIR="${parent}/.mayaagenticway.previous.$$"
    rm -rf "${BACKUP_DIR}"
    mv "${TARGET}" "${BACKUP_DIR}" || die "Could not move the previous bundle aside."
  fi

  if ! mv "${STAGE_DIR}" "${TARGET}"; then
    if [[ -n "${BACKUP_DIR}" && -d "${BACKUP_DIR}" ]]; then
      mv "${BACKUP_DIR}" "${TARGET}" 2>/dev/null || true
      BACKUP_DIR=""
    fi
    die "Could not activate the new bundle at ${TARGET}."
  fi
  STAGE_DIR=""

  if [[ -n "${BACKUP_DIR}" && -d "${BACKUP_DIR}" ]]; then
    rm -rf "${BACKUP_DIR}"
    BACKUP_DIR=""
  fi

  ok "Mayaagenticway installed at ${TARGET}"
  ok "Global rules: AGENTS.md"
  ok "Skills: ${skill_count}"
}

if SOURCE_DIR="$(find_local_source)"; then
  info "Installing from local checkout: ${SOURCE_DIR}"
else
  SOURCE_DIR="$(download_source)"
  info "Installing from downloaded archive: ${SOURCE_DIR}"
fi

install_bundle "${SOURCE_DIR}"
