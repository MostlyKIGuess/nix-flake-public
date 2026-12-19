{ pkgs, inputs, ... }:
{
  home.packages = with pkgs; [
    # CLI utilities
    fastfetch
    ncdu
    duf
    tree
    which
    trash-cli
    yazi
    bat
    fd
    ripgrep
    eza
    zoxide
    bc
    jq
    nix-prefetch-git
    pkgs.appimage-run # not on unstable-small
    cachix
    tldr
    glow
    git-crypt

    # Build tools
    gcc
    clang-tools

    # Archives
    zip
    xz
    unzip
    p7zip

    # Media
    ffmpeg
    vlc
    mpv
    obs-studio
    spotify
    pavucontrol
    image-roll

    # Productivity / notes
    obsidian
    ente-auth
    sioyek
    loupe
    foliate
    libreoffice
    poppler-utils
    texliveFull
    # pandoc
    typst

    # Communication
    signal-desktop
    vesktop # discord client
    element-desktop
    slack
    sox

    # Development
    brave
    rerun
    television
    python3Packages.jupytext
    uv
    python3
    gnome-text-editor

    # AI
    claude-code
    opencode
    codex
    antigravity-cli
    inputs.herdr.packages.x86_64-linux.default

    # System / desktop
    nautilus
    xfce4-power-manager
    btop
    nvtopPackages.full
    sysstat
    lm_sensors
    ethtool
    pciutils
    usbutils
    htop
    gnome-boxes
    nwg-displays
    wl-clipboard
    grimblast
    wlogout
    quickshell
    qbittorrent
    blender
    cron

  ];
}
