{ lib, ... }:
{
  den.aspects.system.networking.firewall = {
    # Block outbound traffic to known malware distribution IPs on all hosts.
    firewall.nftOutputDropIps = [
      "89.127.233.127"
      "89.126.250.172"
    ];

    nixos =
      { firewall, ... }:
      let
        tcpPorts = lib.unique (lib.concatMap (e: e.tcpPorts or [ ]) firewall);
        udpPorts = lib.unique (lib.concatMap (e: e.udpPorts or [ ]) firewall);
        dropIps = lib.unique (lib.concatMap (e: e.nftOutputDropIps or [ ]) firewall);

        ifaceEntries = lib.concatMap (
          e:
          lib.mapAttrsToList (iface: rules: {
            inherit iface;
            tcp = rules.tcpPorts or [ ];
            udp = rules.udpPorts or [ ];
          }) (e.interfaces or { })
        ) firewall;

        groupedIfaces = lib.groupBy (x: x.iface) ifaceEntries;
        interfaces = lib.mapAttrs (_: entries: {
          allowedTCPPorts = lib.unique (lib.concatMap (x: x.tcp) entries);
          allowedUDPPorts = lib.unique (lib.concatMap (x: x.udp) entries);
        }) groupedIfaces;
      in
      {
        networking.nftables.enable = true;

        networking.firewall = {
          enable = lib.mkDefault true;
          allowedTCPPorts = tcpPorts;
          allowedUDPPorts = udpPorts;
          inherit interfaces;
        };

        networking.nftables.tables.output-drop = lib.mkIf (dropIps != [ ]) {
          family = "inet";
          content = ''
            chain output {
              type filter hook output priority filter; policy accept;
              ip daddr { ${lib.concatStringsSep ", " dropIps} } drop
            }
          '';
        };
      };
  };
}
