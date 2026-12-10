#!/usr/bin/env bash
set -euo pipefail

run() {
  printf '\n$'
  printf ' %q' "$@"
  printf '\n'
  "$@"
}

check_version() {
  local command_name="$1"
  local expected="$2"
  local output

  output="$("${command_name}" --version)"
  printf '%s version: %s\n' "${command_name}" "${output}"
  case "${output}" in
    *"${expected}"*) ;;
    *)
      printf 'expected %s version to contain %s\n' "${command_name}" "${expected}" >&2
      return 1
      ;;
  esac
}

run node --version
node --version | grep -E '^v24\.' >/dev/null

grep -q '^PATH="/opt/node24/bin:' /etc/environment \
  || { printf '/etc/environment does not include node24\n' >&2; exit 1; }

check_version opencode 2.4.6
check_version claude 2.1.340
check_version pi 1.8.0

run opencode --help
run claude --help

# Pi initializes its state directory even for --help. Use disposable state so
# the smoke test does not require or populate the workspace state mount.
pi_state_dir="$(mktemp -d)"
trap 'rm -rf "${pi_state_dir}"' EXIT
run env \
  PI_CODING_AGENT_DIR="${pi_state_dir}/pi" \
  PI_CODING_AGENT_SESSION_DIR="${pi_state_dir}/pi/sessions" \
  pi --help

printf '\ndev-agents smoke test passed\n'
