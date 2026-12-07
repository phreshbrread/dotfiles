{ config, pkgs, lib, ... }:

{
  # Enable modules
  macbook-pkgs.enable    = true;
  systemdBoot.enable     = true;
  xorg.enable            = true;
  virtualMachines.enable = true;
  ssh.enable             = true;
  syncthing.enable       = true;
  gaming.enable          = true;
  devTools.enable        = true;
  reaper.enable          = true;
  i3.enable              = true;
  pipewire.enable        = true;

  # Enable AwesomeWM
  services.xserver.windowManager.awesome.enable = true;

  # Set kernel packages
  boot.kernelPackages = pkgs.linuxPackages;

  # Ensure OSS wifi modules don't conflict with proprietary broadcom_sta driver
  boot = {
    extraModulePackages      = [ config.boot.kernelPackages.broadcom_sta ];
    kernelModules            = [ "wl" ];
    blacklistedKernelModules = [ "b43" "bcma" "ssb" "brcmfmac" "brcmsmac" ];
  };

  # Hostname
  networking.hostName = "fentbook";

  # KDE Connect
  programs.kdeconnect.enable = true;

  # Systemd-boot
  boot.loader = {
    efi.canTouchEfiVariables = true;
    systemd-boot = {
      enable             = true;
      configurationLimit = 5;
      memtest86.enable   = true;
      extraEntries = {
        # Custom Gentoo partition boot entry
        "gentoo.conf" = ''
          title Gentoo
          efi   /efi/gentoo/grubx64.efi
        '';
      };
    };
  };

  # Environment variables
  environment.variables = { };
  environment.sessionVariables = {
    GDK_SCALE                   = "1";
    GDK_DPI_SCALE               = "0.5";
    QT_AUTO_SCREEN_SCALE_FACTOR = "1";
    PROTON_USE_WINED3D          = "1";
    _JAVA_OPTIONS               = "-Dsun.java2d.uiScale=2";
    PATH                        = [ "$HOME/.cargo/bin" ];
  };

  # Define user account
  users.users.brad = {
    isNormalUser = true;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    shell = pkgs.fish;
  };

  # Intel graphics
  hardware.graphics = {
    enable      = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-vaapi-driver
      libvdpau-va-gl
    ];
  };
  hardware.graphics.extraPackages32 = [ pkgs.pkgsi686Linux.intel-vaapi-driver ];

  # Use ly
  services.displayManager.ly.enable = true;

  # Touchpad settings
  services.libinput = {
    enable = true;
    touchpad = {
      accelProfile       = "flat"; # Disable touchpad acceleration
      accelSpeed         = "0.7";  # Set cursor speed
      naturalScrolling   = true;
      disableWhileTyping = true;
      tapping            = true;
    };
  };

  # Disable firewall
  networking.firewall.enable = lib.mkForce false;

  # Declare flatpaks
  services.flatpak.packages = [
    "org.polymc.PolyMC"
    "org.jdownloader.JDownloader"
  ];

  # Ignore power key
  services.logind.settings.Login = {
    HandlePowerKey = "ignore";
  };

  # Initial system state version (no need to change)
  system.stateVersion = "24.11";
}
