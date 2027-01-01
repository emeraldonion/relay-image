#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p output
set --
[ -z "${RELAY_KEYS:-}" ] || set -- -v "$RELAY_KEYS:/relay-keys" -e OVERRIDE="--override-input relay-keys path:/relay-keys"
podman run --rm --privileged -v relay-nix:/nix -v "$PWD:/src" -w /src "$@" docker.io/nixos/nix:2.34.1 sh -euc '
    nix --extra-experimental-features "nix-command flakes" --option sandbox true \
        build path:/src ${OVERRIDE:-} --no-write-lock-file -o /tmp/out
    cp -f /tmp/out/initrd output/initrd'
sha256sum output/initrd
