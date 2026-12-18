# OPNsense inventory. See modules/opnsense for how each entry is applied.

locals {
  # OPNsense interface identifiers, assigned in the UI
  interface = {
    lan              = "lan"
    internal         = "opt1"
    office           = "opt2"
    camera           = "opt3"
    virtual_machines = "opt4"
    iot              = "opt5"
    guest            = "opt6"
  }

  vlans = {
    internal         = { description = "INTERNAL", device = "vlan01", tag = 100 }
    office           = { description = "OFFICE", device = "vlan02", tag = 200 }
    camera           = { description = "CAMERA", device = "vlan03", tag = 300 }
    virtual_machines = { description = "VIRTUALMACHINES", device = "vlan04", tag = 400 }
    iot              = { description = "IOT", device = "vlan05", tag = 500 }
    guest            = { description = "GUEST", device = "vlan06", tag = 600 }
  }

  # Private ranges. Each non-trusted VLAN blocks these before its internet
  # pass, so reaching the internet never means reaching another network.
  firewall_aliases = {
    RFC1918 = {
      type        = "network"
      description = "Private IPv4 ranges"
      content     = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]
    }
    lan_Epson_Printer = {
      type        = "mac"
      description = "Epson Printer"
      content     = ["68:55:d4:31:1e:f2"]
    }
  }

  # Rules are inbound, from the interface's own network, and pass unless they
  # override action, protocol, source or destination. Anything unmatched is
  # denied by OPNsense. Sequence numbers are in blocks of 100 per interface:
  #   x01-x09 DNS/NTP to OPNsense   x11-x78 specific allows
  #   x79 block the firewall itself (its WAN address is not in RFC1918)
  #   x80 block RFC1918             x90 allow internet
  # "(self)" is OPNsense's "This Firewall". LAN keep their
  # allow-all rules.
  truenas_ip = "10.0.0.14"

  firewall_rules = {
    lan_ipv4 = { interface = local.interface.lan, sequence = 1, description = "Default allow LAN to any rule" }
    lan_ipv6 = { interface = local.interface.lan, sequence = 11, description = "Default allow LAN IPv6 to any rule", ip_protocol = "inet6" }

    internal_dns        = { interface = local.interface.internal, sequence = 101, description = "internal>fw: DNS", protocol = "TCP/UDP", destination_net = "(self)", destination_port = "53" }
    internal_dns_ipv6   = { interface = local.interface.internal, sequence = 102, description = "internal>fw: DNS IPv6", ip_protocol = "inet6", protocol = "TCP/UDP", destination_net = "(self)", destination_port = "53" }
    internal_ipv4       = { interface = local.interface.internal, sequence = 111, description = "internal>vm: services", destination_net = local.interface.virtual_machines }
    internal_fw_ui      = { interface = local.interface.internal, sequence = 121, description = "internal>fw: web UI and API", protocol = "TCP", destination_net = "(self)", destination_port = "443" }
    internal_fw_adguard = { interface = local.interface.internal, sequence = 122, description = "internal>fw: AdGuard API", protocol = "TCP", destination_net = "(self)", destination_port = "3000" }
    internal_truenas    = { interface = local.interface.internal, sequence = 123, description = "internal>truenas: all services", destination_net = local.truenas_ip }
    internal_fw_ssh     = { interface = local.interface.internal, sequence = 124, description = "internal>fw: SSH", protocol = "TCP", destination_net = "(self)", destination_port = "22" }
    internal_camera     = { interface = local.interface.internal, sequence = 125, description = "internal>camera: camera admin", protocol = "TCP", destination_net = local.interface.camera }
    internal_printer    = { interface = local.interface.internal, sequence = 126, description = "internal>lan: printer", protocol = "TCP", destination_net = "lan_Epson_Printer", destination_port = "9100" }
    internal_firewall   = { interface = local.interface.internal, sequence = 179, description = "internal>fw: block", action = "block", destination_net = "(self)", log = true }
    internal_private    = { interface = local.interface.internal, sequence = 180, description = "internal>rfc1918: block", action = "block", destination_net = "RFC1918", log = true }
    internal_internet   = { interface = local.interface.internal, sequence = 190, description = "internal>wan: internet" }

    camera_ntp = { interface = local.interface.camera, sequence = 301, description = "camera>fw: NTP", protocol = "UDP", destination_net = "(self)", destination_port = "123" }

    virtual_machines_dns      = { interface = local.interface.virtual_machines, sequence = 401, description = "vm>fw: DNS", protocol = "TCP/UDP", destination_net = "(self)", destination_port = "53" }
    virtual_machines_ntp      = { interface = local.interface.virtual_machines, sequence = 402, description = "vm>fw: NTP", protocol = "UDP", destination_net = "(self)", destination_port = "123" }
    virtual_machines_camera   = { interface = local.interface.virtual_machines, sequence = 403, description = "vm>camera: nvr pull", destination_net = local.interface.camera }
    virtual_machines_ipv4     = { interface = local.interface.virtual_machines, sequence = 411, description = "vm>truenas: storage (temporary, narrow ports)", destination_net = local.truenas_ip }
    virtual_machines_fw_api   = { interface = local.interface.virtual_machines, sequence = 412, description = "vm>fw: web UI and API (external-dns)", protocol = "TCP", destination_net = "(self)", destination_port = "443" }
    virtual_machines_firewall = { interface = local.interface.virtual_machines, sequence = 479, description = "vm>fw: block", action = "block", destination_net = "(self)", log = true }
    virtual_machines_private  = { interface = local.interface.virtual_machines, sequence = 480, description = "vm>rfc1918: block", action = "block", destination_net = "RFC1918", log = true }
    virtual_machines_internet = { interface = local.interface.virtual_machines, sequence = 490, description = "vm>wan: internet" }

    office_dns      = { interface = local.interface.office, sequence = 501, description = "office>fw: DNS", protocol = "TCP/UDP", destination_net = "(self)", destination_port = "53" }
    office_firewall = { interface = local.interface.office, sequence = 579, description = "office>fw: block", action = "block", destination_net = "(self)", log = true }
    office_private  = { interface = local.interface.office, sequence = 580, description = "office>rfc1918: block", action = "block", destination_net = "RFC1918", log = true }
    office_internet = { interface = local.interface.office, sequence = 590, description = "office>wan: internet" }

    iot_dns      = { interface = local.interface.iot, sequence = 601, description = "iot>fw: DNS", protocol = "TCP/UDP", destination_net = "(self)", destination_port = "53" }
    iot_firewall = { interface = local.interface.iot, sequence = 679, description = "iot>fw: block", action = "block", destination_net = "(self)", log = true }
    iot_private  = { interface = local.interface.iot, sequence = 680, description = "iot>rfc1918: block", action = "block", destination_net = "RFC1918", log = true }
    iot_internet = { interface = local.interface.iot, sequence = 690, description = "iot>wan: internet" }

    guest_dns      = { interface = local.interface.guest, sequence = 701, description = "guest>fw: DNS", protocol = "TCP/UDP", destination_net = "(self)", destination_port = "53" }
    guest_firewall = { interface = local.interface.guest, sequence = 779, description = "guest>fw: block", action = "block", destination_net = "(self)", log = true }
    guest_private  = { interface = local.interface.guest, sequence = 780, description = "guest>rfc1918: block", action = "block", destination_net = "RFC1918", log = true }
    guest_internet = { interface = local.interface.guest, sequence = 790, description = "guest>wan: internet" }
  }

  interfaces = {
    wan              = { device = "igc0", block_bogons = true, block_private = true, ipv4_type = "dhcp", ipv6_type = "dhcp6" }
    lan              = { device = "igc1", ipv4_type = "staticv4", ipv4_address = "10.0.0.1/24", ipv6_type = "track6", track6_interface = "wan", track6_prefix_id = "0x0" }
    internal         = { device = "vlan01", description = "INTERNAL", ipv4_type = "staticv4", ipv4_address = "10.0.10.1/24", ipv6_type = "track6", track6_interface = "wan", track6_prefix_id = "0x1" }
    office           = { device = "vlan02", description = "OFFICE", ipv4_type = "staticv4", ipv4_address = "10.0.20.1/24" }
    camera           = { device = "vlan03", description = "CAMERA", ipv4_type = "staticv4", ipv4_address = "10.0.30.1/24" }
    virtual_machines = { device = "vlan04", description = "VIRTUALMACHINES", ipv4_type = "staticv4", ipv4_address = "10.0.40.1/24" }
    iot              = { device = "vlan05", description = "IOT", ipv4_type = "staticv4", ipv4_address = "10.0.50.1/24" }
    guest            = { device = "vlan06", description = "GUEST", ipv4_type = "staticv4", ipv4_address = "10.0.60.1/24" }
  }

  dnsmasq_ranges = {
    lan              = { interface = local.interface.lan, start = "10.0.0.2", end = "10.0.0.254" }
    lan_ipv6         = { interface = local.interface.lan, start = "::1000", end = "::2000", constructor = local.interface.lan }
    internal         = { interface = local.interface.internal, start = "10.0.10.2", end = "10.0.10.254" }
    internal_ipv6    = { interface = local.interface.internal, start = "::1000", end = "::2000", constructor = local.interface.internal }
    office           = { interface = local.interface.office, start = "10.0.20.2", end = "10.0.20.254" }
    camera           = { interface = local.interface.camera, start = "10.0.30.2", end = "10.0.30.254", domain = "cam.home.arpa" }
    virtual_machines = { interface = local.interface.virtual_machines, start = "10.0.40.2", end = "10.0.40.254" }
    iot              = { interface = local.interface.iot, start = "10.0.50.2", end = "10.0.50.254" }
    guest            = { interface = local.interface.guest, start = "10.0.60.2", end = "10.0.60.254" }
  }

  dnsmasq_hosts = {
    inf_02  = { hostname = "INF-02", ip = "10.0.0.2", mac = "48:22:54:d4:63:f9" }
    inf_03  = { hostname = "INF-03", ip = "10.0.0.3", mac = "48:22:54:d4:4e:29" }
    inf_05  = { hostname = "INF-05", ip = "10.0.0.4", mac = "f4:e2:c6:40:1f:e6" }
    truenas = { hostname = "truenas", ip = "10.0.0.14", mac = "00:25:22:c2:d2:46" }

    # Cameras also send a client ID: 01 (Ethernet) followed by the MAC.
    front_north = { hostname = "Front_North", ip = "10.0.30.11", mac = "9c:8e:cd:3f:cc:35", client_id = "01:9c:8e:cd:3f:cc:35" }
    front_south = { hostname = "Front_South", ip = "10.0.30.14", mac = "9c:8e:cd:3f:c2:d1", client_id = "01:9c:8e:cd:3f:c2:d1" }
    back_north  = { hostname = "Back_North", ip = "10.0.30.12", mac = "9c:8e:cd:3f:c6:67", client_id = "01:9c:8e:cd:3f:c6:67" }
    back_south  = { hostname = "Back_South", ip = "10.0.30.13", mac = "9c:8e:cd:3f:c4:e5", client_id = "01:9c:8e:cd:3f:c4:e5" }
  }

  # An empty domain forwards all queries.
  unbound_forwards = {
    dnsmasq_home_arpa    = { domain = "home.arpa", server_ip = "127.0.0.1", server_port = 53053 }
    cloudflare_primary   = { server_ip = "1.1.1.1", verify_cn = "cloudflare-dns.com" }
    cloudflare_secondary = { server_ip = "1.0.0.1", verify_cn = "cloudflare-dns.com" }
    quad9_primary        = { server_ip = "9.9.9.9", verify_cn = "dns.quad9.net" }
    quad9_secondary      = { server_ip = "149.112.112.112", verify_cn = "dns.quad9.net" }
  }
}

module "opnsense" {
  source = "./modules/opnsense"

  lan_device       = "igc1"
  vlans            = local.vlans
  firewall_aliases = local.firewall_aliases
  firewall_rules   = local.firewall_rules
  dnsmasq_hosts    = local.dnsmasq_hosts
  dnsmasq_ranges   = local.dnsmasq_ranges
  interfaces       = local.interfaces

  dnsmasq_interfaces = values(local.interface)
  unbound_forwards   = local.unbound_forwards

  # Every interface but WAN. Loopback is not selectable; Unbound always
  # listens on it.
  unbound_listen_interfaces = values(local.interface)

  # Resolves every name under the domain to the internal Envoy gateway.
  internal_wildcard = {
    domain = "jacob-williams.me"
    server = "10.0.40.3"
  }
}
