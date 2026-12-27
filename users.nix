{ ... }:
let
  mkUserDefaults =
    u:
    {
      isNormalUser = true;
      extraGroups = [ "networkmanager" ];
    }
    // u;
in
{
  root = mkUserDefaults {
    isNormalUser = false;
    extraGroups = [ ];
    hashedPassword = "!"; # no root login. ever.
  };

  admin = mkUserDefaults {
    extraGroups = [
      "wheel"
      "admin"
    ];
    initialHashedPassword = "$y$j9T$mtNP7ekEgRR.BRXeaLEHm1$u0jSv.0krJUqnWOZPKfgoCsj06lT39wRTxyZsc5kE19";
  };

  dev = mkUserDefaults {
    extraGroups = [ "networkmanager" ];
    password = "";
  };

  gaming = mkUserDefaults {
    extraGroups = [
      "gamemode"
      "networkmanager"
    ];
    password = "";
  };

  school = mkUserDefaults {
    extraGroups = [
      "networkmanager"
    ];
    password = "";
  };
}
