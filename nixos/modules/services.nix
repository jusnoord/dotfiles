{ ... }:

{
  services = {
    # NTP
    chrony = {
      enable = true;
      servers = [
        "0.north-america.pool.ntp.org"
        "1.north-america.pool.ntp.org"
        "2.north-america.pool.ntp.org"
        "time.cloudflare.com"
      ];

      # rtcfile/rtcautotrim wrote a bad time into the RTC after hibernate resumes,
      # which then came back on the next resume; let the kernel sync the RTC instead
      enableRTCTrimming = false;

      # step whenever the clock is >1s off, not just in the first 3 updates
      # (the makestep option's limit can't be -1, so set it directly)
      makestep.enable = false;
      extraConfig = ''
        rtcsync
        makestep 1 -1
      '';
    };

    playerctld.enable = true;

    # tailscale
    tailscale = {
      enable = true;
      extraSetFlags = [ "--operator=door" ];
    };

    # keyring
    gnome.gnome-keyring.enable = true;

    # StartTree server
    static-web-server = {
      enable = true;
      root = "/home/door/.cache/StartTree/";
    };

    # flatpak
    flatpak.enable = true;
  };
}
