{ ... }:
{
  nixpkgs.overlays = [
    (final: prev: {
      linuxKernel = prev.linuxKernel // {
        packagesFor =
          kernel:
          (prev.linuxKernel.packagesFor kernel).extend (
            kfinal: kprev: {
              vmware = kprev.vmware.overrideAttrs (old: {
                postInstall = (old.postInstall or "") + ''
                  find "$out/lib/modules" -type f \
                    \( -name "*.ko" -o -name "*.ko.xz" -o -name "*.ko.zst" \) |
                  while read -r mod; do
                    base="''${mod%.xz}"
                    base="''${base%.zst}"
                    touch "$base.cer"
                  done
                '';
              });
            }
          );
      };
    })
  ];
}
