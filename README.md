# relay-image

This repository houses the image builder for [Emerald Onion](https://emeraldonion.org/)'s Tor relay images.

One image for relays and onion services. [relay-keys](https://code.disobey.net/EmeraldOnion/relay-keys) is init and gets the Tor keys over SEV-SNP attestation.

```
echo '<host:port> <server public key>' > root/etc/relay-keys
./build.sh
```

Use `RELAY_KEYS=/path/to/relay-keys ./build.sh` to build with a local checkout.

`output/initrd` is reproducible. `files.txt` is everything that goes in it, `root/` is our config, Alpine packages are pinned in `flake.nix`.

Each release is accompanied by a CycloneDX based SBOM, published alongside the image as a release artefact.
