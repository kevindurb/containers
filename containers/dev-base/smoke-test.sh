#!/usr/bin/env bash
set -euo pipefail

fail() {
  printf 'smoke test failed: %s\n' "$*" >&2
  exit 1
}

run() {
  printf '\n$'
  printf ' %q' "$@"
  printf '\n'
  "$@"
}

[ "$(id -u)" -ne 0 ] || fail 'the container is running as root'
[ "$(id -un)" = 'vscode' ] || fail "expected vscode, got $(id -un)"
[ "$HOME" = '/home/vscode' ] || fail "unexpected HOME: $HOME"

case ":$PATH:" in
  *:/home/linuxbrew/.linuxbrew/bin:*) ;;
  *) fail 'Linuxbrew bin is missing from PATH' ;;
esac

[ "$(brew --prefix)" = '/home/linuxbrew/.linuxbrew' ] || fail 'unexpected Homebrew prefix'
grep -q '^PATH="/home/vscode/.local/bin:' /etc/environment \
  || fail '/etc/environment does not include the user bin directory'
login_shell="$(getent passwd vscode | cut -d: -f7)"
[ "$login_shell" = '/bin/bash' ] || fail "login shell is $login_shell"

run brew --version
run nvim --version
run nvim --headless -u NONE -i NONE --noplugin '+lua assert(vim.fn.has("nvim") == 1)' +qa
run tree-sitter --version
run fish --version
run fish -c 'fisher --version'
run tmux -V
run sesh --version
run starship --version
run zoxide --version
run fzf --version
run rg --version
run bat --version
run eza --version
run git --version
run git lfs version
run delta --version
run lazygit --version
run just --version
run chezmoi --version
run jq --version
run yq --version
run curl --version
run wget --version
run shellcheck --version
run stylua --version
run taplo --version
run yamlfmt -version
run yamllint --version
run cc --version
run make --version

printf '\ndev-base smoke test passed\n'
