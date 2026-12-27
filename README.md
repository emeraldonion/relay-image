# relay-image

This repository houses the image builder for [Emerald Onion](https://emeraldonion.org/)'s Tor relay images.

It builds UKI images based that are ready-to use by injecting Tor's relay identity keys at runtime using EFI variables, which are read by the [relay-init](https://code.disobey.net/EmeraldOnion/relay-init) service.

Each release is accompanied by a CycloneDX based SBOM, published alongside the image as a release artefact.
