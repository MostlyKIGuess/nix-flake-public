{ pkgs, lib, host, ... }:
let
  python = pkgs.python3.withPackages (packages: with packages; [
    httpx
    openvino
    openvino-genai
    openvino-tokenizers
    pypdfium2
    pillow
    numpy
  ]);

  app = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./server.py
      ./sdxl.py
      ./transcribe.py
      ./index.html
      ./manifest.webmanifest
      ./icons
      ./examples
    ];
  };

  port = "4210";
in
# OpenVINO's GPU plugin is for Intel graphics, so only bunny gets it. og's NVIDIA card has no use for it.
lib.mkIf (host == "bunny") {
  systemd.user.services.local-ai = {
    Unit.Description = "Local chat and image models on the Intel iGPU, http://127.0.0.1:${port}";
    Install.WantedBy = [ "default.target" ];
    Service = {
      ExecStart = "${python}/bin/python ${app}/server.py";
      Environment = [
        "LOCAL_AI_HTML=${app}/index.html"
        "LOCAL_AI_PORT=${port}"
        "LOCAL_AI_FFMPEG=${pkgs.ffmpeg-headless}/bin/ffmpeg"
        # Like Jellyfin: on every interface, with the firewall open for this port on tailscale0 only
        # (hosts/bunny/default.nix). `tailscale serve --https=443` adds https://bunny.tail5933ee.ts.net.
        "LOCAL_AI_BIND=0.0.0.0"
        "LOCAL_AI_HOSTS=bunny:${port},100.112.109.101:${port},bunny.tail5933ee.ts.net:${port},bunny.tail5933ee.ts.net"
      ];
      Restart = "on-failure";
    };
  };
}
