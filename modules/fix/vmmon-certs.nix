{ ... }:
{
  nixpkgs.overlays = [
    (final: prev: {
      linuxPackages_latest = prev.linuxPackages_latest.extend (
        lpFinal: lpPrev: {
          vmware = lpPrev.vmware.overrideAttrs (old: {
            postInstall = (old.postInstall or "") + ''
              find "$out/lib/modules" -type f \
                \( -name "*.ko" -o -name "*.ko.xz" -o -name "*.ko.zst" \) |
              while IFS= read -r mod; do
                base="''${mod%.xz}"
                base="''${base%.zst}"
                touch "$base.cer"
              done
            '';
          });
        }
      );
    })
  ];
}
