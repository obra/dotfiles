#!/bin/sh
# test_gitconfig.sh — verify the shared .gitconfig resolves correctly on both
# platforms: Linux gets no macOS-only settings, macOS gets them via the
# manifest-tagged macos include, and both use the deployed global ignore file.
set -u
HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
. "$HERE/assert.sh"
REPO="$HERE/.."
TMP=$(mktempd)

# deploy <home> [macos] — symlink the gitconfig files the way homedir-manager
# would on that platform.
deploy() {
  mkdir -p "$1/.config/git"
  ln -s "$REPO/.gitconfig" "$1/.gitconfig"
  ln -s "$REPO/.config/git/ignore" "$1/.config/git/ignore"
  if [ "${2:-}" = macos ]; then
    ln -s "$REPO/.config/git/macos.gitconfig" "$1/.config/git/macos.gitconfig"
  fi
}

# gitcfg <home> <git config args...> — read config as that home would see it,
# outside any repo and without the system config.
gitcfg() {
  h=$1; shift
  (cd "$h" && HOME="$h" XDG_CONFIG_HOME="$h/.config" GIT_CONFIG_NOSYSTEM=1 git config "$@" 2>&1)
}

# --- Linux: no macOS include deployed -------------------------------------
LX="$TMP/linux"
deploy "$LX"

gitcfg "$LX" --list >/dev/null
assert_eq 0 $? "linux: config parses with the macOS include absent"

case "$(gitcfg "$LX" --get-all credential.helper)" in
  *osxkeychain*) assert_eq "no osxkeychain" "osxkeychain" "linux: no osxkeychain credential helper" ;;
  *)             assert_eq "no osxkeychain" "no osxkeychain" "linux: no osxkeychain credential helper" ;;
esac
assert_eq "" "$(gitcfg "$LX" --get gpg.program)" "linux: gpg.program left to PATH"
assert_eq "" "$(gitcfg "$LX" --get diff.tool)" "linux: no opendiff difftool"
assert_eq "!gh auth git-credential" \
  "$(gitcfg "$LX" --get-all credential.https://github.com.helper | tail -1)" \
  "linux: github credentials come from gh on PATH"
assert_eq "$LX/.config/git/ignore" "$(gitcfg "$LX" --path --get core.excludesfile)" \
  "linux: global excludes file is the deployed ~/.config/git/ignore"

# --- macOS: include deployed ----------------------------------------------
MAC="$TMP/macos"
deploy "$MAC" macos

case "$(gitcfg "$MAC" --get-all credential.helper)" in
  *osxkeychain*) assert_eq "osxkeychain" "osxkeychain" "macos: osxkeychain credential helper" ;;
  *)             assert_eq "osxkeychain" "missing" "macos: osxkeychain credential helper" ;;
esac
assert_eq "/opt/homebrew/bin/gpg" "$(gitcfg "$MAC" --get gpg.program)" "macos: Homebrew gpg"
assert_eq "opendiff" "$(gitcfg "$MAC" --get diff.tool)" "macos: opendiff difftool"
assert_eq "!gh auth git-credential" \
  "$(gitcfg "$MAC" --get-all credential.https://github.com.helper | tail -1)" \
  "macos: github credentials come from gh on PATH"

# --- the manifest deploys the include on macOS only -----------------------
assert_eq "macos" \
  "$(awk '$1 == ".config/git/macos.gitconfig" { print $2 }' "$REPO/manifest")" \
  "manifest tags .config/git/macos.gitconfig as macos"

rm -rf "$TMP"
printf 'RESULT run=%s failed=%s\n' "$TESTS_RUN" "$TESTS_FAILED"
