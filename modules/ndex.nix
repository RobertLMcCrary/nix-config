{ config, lib, pkgs, ndex, ... }:
let
  ndexPkg = pkgs.buildGoModule {
    pname = "ndex";
    version = ndex.shortRev or "dirty";
    src = "${ndex}/core";
    vendorHash = "sha256-Ql5HJoVCrDbpZvyw33EphEUrqmh7scUcaBm+TWHYqdk="; # update when core/go.sum changes (a build prints the new one)
    subPackages = [ "cmd/ndex" ];
    env.CGO_ENABLED = 0;
    ldflags = [ "-s" "-w" ];
    doCheck = false; # tests run on the Mac before pushing
  };
  hardened = {
    EnvironmentFile = "/etc/ndex/env"; # root:root 0600; systemd reads it before dropping privileges
    DynamicUser = true;
    StateDirectory = "ndex";
    Environment = "HOME=/var/lib/ndex";
    Restart = "always";
    RestartSec = 5;
    NoNewPrivileges = true;
    ProtectSystem = "strict";
    ProtectHome = true; # can't touch agent work in /home
    PrivateTmp = true;
    PrivateDevices = true;
    ProtectKernelTunables = true;
    ProtectKernelModules = true;
    ProtectControlGroups = true;
    RestrictNamespaces = true;
    LockPersonality = true;
    MemoryDenyWriteExecute = true;
    SystemCallArchitectures = "native";
    RestrictAddressFamilies = [ "AF_INET" "AF_INET6" "AF_UNIX" ];
    MemoryMax = "1G"; # keep agents' builds safe from a runaway sync
  };
  unit = description: cmd: {
    inherit description;
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = hardened // { ExecStart = "${ndexPkg}/bin/ndex ${cmd}"; };
  };
in
{
  systemd.services.ndex-api = unit "Ndex API (uploads, dashboard API, remote MCP)" "api -addr 127.0.0.1:8787";
  systemd.services.ndex-worker = unit "Ndex worker (cloud source syncs)" "worker";

  # Public ingress: Cloudflare Tunnel "ndex-toughbook" (outbound-only, no open ports)
  # routes https://api.ndex.life -> 127.0.0.1:8787. The tunnel's ingress rules live in
  # Cloudflare; only its connector token is here, in /etc/ndex/cloudflared-token
  # (root:root 0600), handed over with LoadCredential so the service never reads /etc.
  systemd.services.ndex-tunnel = {
    description = "Cloudflare Tunnel for api.ndex.life";
    after = [ "network-online.target" "ndex-api.service" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = builtins.removeAttrs hardened [ "EnvironmentFile" "StateDirectory" "Environment" ] // {
      LoadCredential = "token:/etc/ndex/cloudflared-token";
      RestrictAddressFamilies = [ "AF_INET" "AF_INET6" "AF_UNIX" "AF_NETLINK" ];
      ExecStart = "${pkgs.cloudflared}/bin/cloudflared tunnel --no-autoupdate run --token-file %d/token";
    };
  };
}
