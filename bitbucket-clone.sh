#!/usr/bin/env bash

WORKSPACE="91t"
TARGET_DIR="$HOME/office"

# Ensure target dir exists
mkdir -p "$TARGET_DIR"
cd "$TARGET_DIR" || exit

echo "📦 Fetching repositories..."

repos=$(curl -s -u "$BITBUCKET_EMAIL:$BITBUCKET_TOKEN" \
"https://api.bitbucket.org/2.0/repositories/$WORKSPACE?pagelen=100" | \
jq -r '.values[] | .links.clone[] | select(.name=="ssh") | .href')

if [ -z "$repos" ]; then
  echo "❌ No repositories found. Check your token or workspace."
  exit 1
fi

echo "🔍 Select repositories to clone (TAB to select multiple):"

selected=$(echo "$repos" | fzf --multi --prompt="Select repos > ")

if [ -z "$selected" ]; then
  echo "❌ No repositories selected."
  exit 0
fi

echo "$selected" | while read repo; do
  repo_name=$(basename "$repo" .git)

  if [ -d "$repo_name" ]; then
    echo "⏭️  Skipping $repo_name (already exists)"
  else
    echo "⬇️  Cloning $repo_name..."
    git clone "$repo"
  fi
done

echo "✅ Done!"
