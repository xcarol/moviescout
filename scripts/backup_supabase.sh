#!/usr/bin/env bash
set -euo pipefail

# --- Configuration ---
BACKUP_DIR="${HOME}/backups/moviescout"
MAX_BACKUPS=30
MAX_AGE_DAYS=30
CONFIG_FILE="${HOME}/.config/moviescout/backup.env"
FILE_PREFIX="moviescout_backup"
# ---------------------

umask 077

if [[ ! -f "${CONFIG_FILE}" ]]; then
  echo "Error: missing config file ${CONFIG_FILE}" >&2
  exit 1
fi

config_perms="$(stat -c '%a' "${CONFIG_FILE}")"
if [[ "${config_perms}" != "600" && "${config_perms}" != "400" ]]; then
  echo "Error: ${CONFIG_FILE} permissions are ${config_perms}; run: chmod 600 ${CONFIG_FILE}" >&2
  exit 1
fi

# shellcheck source=/dev/null
source "${CONFIG_FILE}"

: "${SUPABASE_DB_URL:?SUPABASE_DB_URL must be set in ${CONFIG_FILE}}"
: "${GPG_RECIPIENT:?GPG_RECIPIENT must be set in ${CONFIG_FILE}}"

for cmd in pg_dump gzip gpg; do
  if ! command -v "${cmd}" >/dev/null 2>&1; then
    echo "Error: required command '${cmd}' not found" >&2
    exit 1
  fi
done

mkdir -p "${BACKUP_DIR}"
chmod 700 "${BACKUP_DIR}"

today="$(date -u +'%Y%m%d')"
output_file="${BACKUP_DIR}/${FILE_PREFIX}_${today}.sql.gz.gpg"
temp_file="${output_file}.tmp"

if [[ -s "${output_file}" ]]; then
  echo "Backup already exists for ${today}, skipping."
  exit 0
fi

cleanup() {
  rm -f "${temp_file}"
}
trap cleanup EXIT

# Stream straight from pg_dump through gzip into GPG so plaintext SQL never touches disk.
pg_dump "${SUPABASE_DB_URL}" \
  | gzip -c \
  | gpg --batch --yes --trust-model always --encrypt --recipient "${GPG_RECIPIENT}" --output "${temp_file}"

if [[ ! -s "${temp_file}" ]]; then
  echo "Error: generated backup file is empty" >&2
  exit 1
fi

mv "${temp_file}" "${output_file}"
echo "Backup created: ${output_file} ($(du -h "${output_file}" | cut -f1))"

if [[ "${MAX_AGE_DAYS}" -gt 0 ]]; then
  find "${BACKUP_DIR}" -maxdepth 1 -type f -name "${FILE_PREFIX}_*.sql.gz.gpg" -mtime "+${MAX_AGE_DAYS}" -delete
fi

if [[ "${MAX_BACKUPS}" -gt 0 ]]; then
  mapfile -t existing_backups < <(
    find "${BACKUP_DIR}" -maxdepth 1 -type f -name "${FILE_PREFIX}_*.sql.gz.gpg" -printf '%T@ %p\n' \
      | sort -rn \
      | cut -d' ' -f2-
  )

  if (( ${#existing_backups[@]} > MAX_BACKUPS )); then
    for old_file in "${existing_backups[@]:MAX_BACKUPS}"; do
      rm -f "${old_file}"
      echo "Pruned old backup: ${old_file}"
    done
  fi
fi
