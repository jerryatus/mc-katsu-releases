#!/usr/bin/env bash
# mc-katsu CLI installer. Based on Multica (https://github.com/multica-ai/multica).
# Install with: curl -fsSL https://mc.katsu.site/install.sh | bash
set -euo pipefail

fail() { echo "mc-katsu: $*" >&2; exit 1; }
download() {
  curl -q -fsSL --proto '=https' --proto-redir '=https' --retry 3 --connect-timeout 15 --max-time 600 -o "$2" "$1"
}

main() {
  local releases=https://github.com/jerryatus/mc-katsu-releases/releases
  local os arch file version digest actual dir
  case "$(uname -s)" in
    Darwin) os=darwin ;;
    Linux) os=linux ;;
    *) fail "Use macOS or Linux, or install.ps1 on Windows." ;;
  esac
  case "$(uname -m)" in
    x86_64|amd64) arch=amd64 ;;
    arm64|aarch64) arch=arm64 ;;
    *) fail "Expected a 64-bit Intel, AMD or ARM processor." ;;
  esac

  tmp=$(mktemp -d)
  trap 'rm -rf -- "$tmp"' EXIT
  # Resolve Latest once. Bind the archive to that exact manifest and version.
  download "$releases/latest/download/checksums.txt" "$tmp/checksums.txt"
  file=$(awk -v suffix="-$os-$arch.tar.gz" '
    NF == 2 && $2 ~ /^mc-katsu-cli-[0-9]+\.[0-9]+\.[0-9]+-/ &&
        substr($2, length($2)-length(suffix)+1) == suffix { print $2 }
  ' "$tmp/checksums.txt")
  [[ "$file" =~ ^mc-katsu-cli-([0-9]+\.[0-9]+\.[0-9]+)-$os-$arch\.tar\.gz$ ]] ||
    fail "Missing or ambiguous archive for $os/$arch."
  version=${BASH_REMATCH[1]}
  digest=$(awk -v file="$file" '$2 == file { print $1 }' "$tmp/checksums.txt")
  [[ "$digest" =~ ^[0-9a-f]{64}$ ]] || fail "Invalid SHA-256 entry."
  download "$releases/download/v$version/$file" "$tmp/$file"
  if command -v sha256sum >/dev/null; then
    actual=$(sha256sum < "$tmp/$file")
  else
    actual=$(shasum -a 256 < "$tmp/$file")
  fi
  [[ "${actual%% *}" == "$digest" ]] || fail "Archive checksum mismatch."
  tar -xzf "$tmp/$file" -C "$tmp" mc-katsu
  [[ -f "$tmp/mc-katsu" && ! -L "$tmp/mc-katsu" && -x "$tmp/mc-katsu" ]] ||
    fail "Invalid CLI binary."

  dir=${MC_KATSU_BIN_DIR:-"$HOME/.local/bin"}
  if [[ -z "${MC_KATSU_BIN_DIR:-}" && ":$PATH:" != *":$dir:"* &&
        ":$PATH:" == *:/usr/local/bin:* && -w /usr/local/bin ]]; then
    dir=/usr/local/bin
  fi
  mkdir -p "$dir"
  [[ ! -d "$dir/mc-katsu" ]] || fail "Destination is a directory."
  # Replace the executable atomically so an active daemon keeps running.
  staged=$(mktemp "$dir/.mc-katsu.XXXXXXXX")
  trap 'rm -rf -- "$tmp"; rm -f -- "$staged"' EXIT
  install -m 755 "$tmp/mc-katsu" "$staged"
  mv -f "$staged" "$dir/mc-katsu"
  echo "Installed mc-katsu $version at $dir/mc-katsu"
  if [[ "$(command -v mc-katsu || true)" != "$dir/mc-katsu" ]]; then
    printf 'Run in this terminal: export PATH=%q:"$PATH"\n' "$dir"
  fi
}

main "$@"
