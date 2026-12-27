{ lib, ... }:
{
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "vmware-workstation"
      "vmware-workstation-25H2u1"
    ];

  virtualisation.vmware.host.enable = true;
}
