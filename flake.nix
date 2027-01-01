{
  description = "Emerald Onion relay image";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/26.11";
    relay-keys = {
      url = "git+https://code.disobey.net/EmeraldOnion/relay-keys";
      flake = false;
    };
  };

  outputs = { nixpkgs, relay-keys, ... }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;

      packages = {
        "community/x86_64/prometheus-node-exporter-1.13.1-r0.apk" = "sha256-mIe66IYayFjGK80XHn9FmaVRIwppWXDCWs+T79AYVhs=";
        "community/x86_64/tor-0.4.9.18-r0.apk" = "sha256-KRg8y5RnUfR2Kz9AHEMS67ktlR9IUcCWhY8/bd70PYg=";
        "main/x86_64/libcap2-2.78-r1.apk" = "sha256-hjGDnOcxFz9AcVeMaFq/4XXXEEWiqkizWZBbXwjmMZI=";
        "main/x86_64/libcrypto3-3.5.10-r0.apk" = "sha256-nDAw7BHtHpPeee0gdeJiHT9AWVWB35H+dZNdcLaKexo=";
        "main/x86_64/libevent-2.1.13-r0.apk" = "sha256-9zGMCWeEvk+M7/7o4iP6dBGaUmEUPcWRyVvU6u2NTQw=";
        "main/x86_64/libseccomp-2.6.2-r0.apk" = "sha256-WgZcICwQT96NSoAnPlA2b5KnscJq9A/AqpoPmwBk2fs=";
        "main/x86_64/libssl3-3.5.10-r0.apk" = "sha256-akcPejmNEVQl8uA5NAj14T5uui7rsRCR9IjlHJHl1do=";
        "main/x86_64/musl-1.2.6-r9.apk" = "sha256-q9VjhWNAlhDSAAmFUFddSC2NjaIRUFJlm+7QpNkF9og=";
        "main/x86_64/nginx-1.30.9-r0.apk" = "sha256-qP4jsCHZMpYOs1H/2Vgd/t1/s1WGnt87Bbl92MD7X1A=";
        "main/x86_64/pcre2-10.49-r0.apk" = "sha256-hJAvIaDGJCnVngblofVyYZ7ufaN3DAcHC9tm3qOVuFw=";
        "main/x86_64/xz-libs-5.8.5-r0.apk" = "sha256-uDGG5j6EcBKslfLt005hzPim4RcHmQLVdt93WEaITVs=";
        "main/x86_64/zlib-1.4-r0.apk" = "sha256-yB8uWAdUpr67mzoXA0CC01z6J1cj1aJ8R+i/36sYrKc=";
        "main/x86_64/zstd-libs-1.6.0-r1.apk" = "sha256-yvSimM2h8wucU43FHNaHGZP0WV0uBcldYR2rMFpxO3s=";
      };

      apks = pkgs.lib.mapAttrsToList (path: hash: pkgs.fetchurl {
        url = "https://dl-cdn.alpinelinux.org/alpine/v3.25/${path}";
        inherit hash;
      }) packages;

      init = pkgs.buildGo126Module {
        name = "relay-keys";
        src = relay-keys;
        vendorHash = null;
        env.CGO_ENABLED = 0;
        ldflags = [ "-s" "-w" ];
      };
    in
    {
      packages.x86_64-linux.default = pkgs.runCommand "relay-image" {
        nativeBuildInputs = [ pkgs.cpio pkgs.zstd ];
      } ''
        mkdir root $out
        for apk in ${toString apks}; do
          tar -xzf $apk -C root --warning=no-unknown-keyword
        done
        cp -r --no-preserve=mode ${./root}/. root
        install -D ${init}/bin/relay-keys root/usr/bin/relay-keys

        mkdir image
        cd root
        cp -a --parents $(cat ${./files.txt}) ../image
        cd ../image
        find . -exec touch -h -d @0 {} +
        find . -mindepth 1 -printf '%P\n' | LC_ALL=C sort |
          cpio -o -H newc -R 0:0 --reproducible --quiet |
          zstd -19 --single-thread > $out/initrd
      '';
    };
}
