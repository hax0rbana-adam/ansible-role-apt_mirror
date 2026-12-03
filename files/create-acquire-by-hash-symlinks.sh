#!/usr/bin/env bash
set -euo pipefail

# Change into the directory where debmirror put its output
if [ -n "$1" ]; then
	cd "$1"
fi

# Look through all the Release files
find "./dists" -type f -name Release -print0 |
while IFS= read -r -d '' release; do
  # Get the suite dir (e.g. ./dists/trixie)
  suite_dir=${release%/*}

  # Loop through all of the lines in the SHA256 section and strip the file size
  awk '
    /^SHA256:/ { in_sha256 = 1; next }
    in_sha256 && /^[^[:space:]]/ { in_sha256 = 0 }
    in_sha256 && NF >= 3 { print $1, $3 }
  ' "$release" |
  while read -r hash relpath; do
    # Release paths are relative to the directory containing Release.
    # e.g. ./dists/trixie/test/binary-arm/Packages.xz
    file="$suite_dir/$relpath"

    # Skip any architectures that we're not mirroring
    [[ -f "$file" ]] || continue

    dir=${file%/*}
    name=${file##*/}
    byhash="$dir/by-hash/SHA256"
    # Make the directory for the symlinks
    mkdir -p "$byhash"
    # Symlink the hash back to the real file
    ln -sfn "../../$name" "$byhash/$hash"
  done
done
