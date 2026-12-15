#!/usr/bin/env bash
# Upload inspected PNG/JPG verification proof files to the orphan `pr-assets` branch
# on GitHub and print Markdown image links for `gh pr comment`.
set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <pr-number> <image-file> [<image-file> ...]" >&2
  exit 1
fi

pr_number="$1"
shift

if ! [[ "$pr_number" =~ ^[1-9][0-9]*$ ]]; then
  echo "Invalid PR number: $pr_number (expected positive integer)" >&2
  exit 1
fi

seen_names=""
for file_path in "$@"; do
  if [ ! -f "$file_path" ]; then
    echo "File not found: $file_path" >&2
    exit 1
  fi
  file_name=$(basename "$file_path")
  if printf '%s\n' "$seen_names" | grep -Fxq "$file_name"; then
    echo "Duplicate filename in batch: $file_name (pass unique filenames)" >&2
    exit 1
  fi
  seen_names="${seen_names}${file_name}"$'\n'
done

repository_url=$(git config --get remote.origin.url)
web_base_url=$(python3 -c '
import re, sys
url = sys.argv[1].rstrip("/")
url = re.sub(r"^ssh://git@([^/]+)/", r"https://\1/", url)
url = re.sub(r"^git@([^:]+):", r"https://\1/", url)
if url.endswith(".git"):
    url = url[:-4]
if not url.startswith("https://"):
    print(f"Unsupported origin URL: {sys.argv[1]}", file=sys.stderr)
    sys.exit(1)
print(url)
' "$repository_url")

temporary_folder=$(mktemp -d)
trap 'rm -rf "$temporary_folder"' EXIT

set +e
git ls-remote --exit-code --heads "$repository_url" pr-assets >/dev/null 2>"$temporary_folder/ls_remote.err"
ls_remote_status=$?
set -e

if [ "$ls_remote_status" -eq 0 ]; then
  git clone --quiet --depth 1 --branch pr-assets "$repository_url" "$temporary_folder/checkout"
elif [ "$ls_remote_status" -eq 2 ]; then
  git clone --quiet --no-checkout --depth 1 "$repository_url" "$temporary_folder/checkout"
  git -C "$temporary_folder/checkout" checkout --orphan pr-assets >/dev/null 2>&1
  git -C "$temporary_folder/checkout" rm -rf --quiet . >/dev/null 2>&1 || true
else
  cat "$temporary_folder/ls_remote.err" >&2
  exit "$ls_remote_status"
fi

target_folder="$temporary_folder/checkout/pr-$pr_number"
mkdir -p "$target_folder"

markdown_links=()
for file_path in "$@"; do
  file_name=$(basename "$file_path")
  cp "$file_path" "$target_folder/$file_name"
  encoded_name=$(python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1]))' "$file_name")
  markdown_links+=("![${file_name%.*}](${web_base_url}/blob/pr-assets/pr-${pr_number}/${encoded_name}?raw=true)")
done

git -C "$temporary_folder/checkout" add "pr-$pr_number"
if ! git -C "$temporary_folder/checkout" diff --cached --quiet; then
  git -C "$temporary_folder/checkout" commit --quiet -m "chore(pr-assets): add verification proof for PR #$pr_number"
  if ! git -C "$temporary_folder/checkout" push --quiet origin pr-assets 2>"$temporary_folder/push.err"; then
    if grep -qiE "non-fast-forward|fetch first|rejected" "$temporary_folder/push.err"; then
      git -C "$temporary_folder/checkout" pull --quiet --rebase origin pr-assets
      git -C "$temporary_folder/checkout" push --quiet origin pr-assets
    else
      cat "$temporary_folder/push.err" >&2
      exit 1
    fi
  fi
fi

printf '%s\n' "${markdown_links[@]}"
