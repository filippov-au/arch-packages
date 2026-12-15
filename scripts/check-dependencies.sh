#!/usr/bin/env bash
# Resolve every package against today's Arch repositories without installing it.
set -euo pipefail
database=$(realpath "${1:?Usage: scripts/check-dependencies.sh PATH_TO_ARCH_PACKAGES_DB}")
[[ -s $database ]] || { echo 'Empty package database' >&2; exit 1; }
docker run --rm -i --platform linux/amd64 \
  --mount "type=bind,source=$database,target=/repository/arch-packages.db,readonly" \
  archlinux:base-devel bash -seu <<'CONTAINER'
# Use an empty local package database. Preinstalled build tools could otherwise
# satisfy a dependency which has already disappeared from Arch.
mkdir -p /tmp/pacman/local
cat >> /etc/pacman.conf <<'EOF'
[arch-packages]
SigLevel = Optional TrustAll
Server = file:///repository
EOF
pacman --dbpath /tmp/pacman -Sy --noconfirm
packages=$(pacman --dbpath /tmp/pacman -Slq arch-packages)
[[ -n $packages ]] || { echo 'No published packages found' >&2; exit 1; }
status=0
for package in $packages; do
  echo "Checking $package"
  if ! pacman --dbpath /tmp/pacman -Sp --noconfirm "arch-packages/$package" >/tmp/plan; then
    cat /tmp/plan >&2
    echo "$package: unresolved dependencies. Review library versions and rebuild with a new pkgrel." >&2
    status=1
  fi
done
exit "$status"
CONTAINER
