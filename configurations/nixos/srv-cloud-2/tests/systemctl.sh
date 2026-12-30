#!/usr/bin/env bash
set -euo pipefail

echo "$*" >>calls
case "$*" in
"start postgresqlBackup-atuin.service")
  gzip -c atuin.sql >atuin.sql.gz
  ;;
"show -P LoadState forgejo.service") echo loaded ;;
"show -P ActiveState forgejo.service")
  cat state
  if [[ -e next-state ]]; then mv next-state state; fi
  ;;
"show -P InactiveEnterTimestampMonotonic forgejo.service")
  cat stopped-at
  if [[ -e next-stop ]]; then mv next-stop stopped-at; fi
  ;;
"--job-mode=fail stop forgejo.service") echo inactive >state ;;
"start forgejo.service")
  [[ ! -e block-start ]]
  echo active >state
  ;;
"is-active --quiet forgejo.service") grep -qx active state ;;
*) exit 1 ;;
esac
