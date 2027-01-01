{ pkgs, lib, host, ... }:
let
  python = pkgs.python3.withPackages (packages: with packages; [
    httpx
    openvino
    # nixpkgs builds openvino against pybind11 3.0 (pkgs/by-name/op/openvino/package.nix) but
    # openvino-genai against the default 3.1, and the two cannot pass tensors to each other: images
    # from the image pipelines and photos into the chat model abort. Building it against 3.0 too fixes both.
    (openvino-genai.override {
      openvino-genai-native = pkgs.openvino-genai.override {
        python3Packages = packages // { pybind11 = packages.pybind11_3_0; };
      };
    })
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
      ./search.py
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
        # Git starts git-crypt by its name to encrypt the journal, and ssh to push it.
        "PATH=${lib.makeBinPath [ pkgs.git pkgs.git-crypt pkgs.openssh ]}"
        # Nobody can answer a password question here, so ssh fails right away instead of waiting.
        "\"GIT_SSH_COMMAND=ssh -o BatchMode=yes -o ConnectTimeout=10\""
        # Like Jellyfin: on every interface, with the firewall open for this port on tailscale0 only
        # (hosts/bunny/default.nix). `tailscale serve --https=443` adds https://bunny.tail5933ee.ts.net.
        "LOCAL_AI_BIND=0.0.0.0"
        "LOCAL_AI_HOSTS=bunny:${port},100.112.109.101:${port},bunny.tail5933ee.ts.net:${port},bunny.tail5933ee.ts.net"
      ];
      Restart = "on-failure";
      # A crash dump would hold whatever prompts and files were in memory.
      LimitCORE = 0;
    };
  };
}
