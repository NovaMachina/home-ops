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
    management       = "opt7"
  }

  vlans = {
    internal         = { description = "INTERNAL", device = "vlan01", tag = 100 }
    office           = { description = "OFFICE", device = "vlan02", tag = 200 }
    camera           = { description = "CAMERA", device = "vlan03", tag = 300 }
    virtual_machines = { description = "VIRTUALMACHINES", device = "vlan04", tag = 400 }
    iot              = { description = "IOT", device = "vlan05", tag = 500 }
    guest            = { description = "GUEST", device = "vlan06", tag = 600 }
  }

  # Each rule passes inbound traffic from the interface's own network to any
  # destination unless it overrides action, protocol, source or destination.
  firewall_rules = {
    lan_ipv4              = { interface = local.interface.lan, sequence = 1, description = "Default allow LAN to any rule" }
    lan_ipv6              = { interface = local.interface.lan, sequence = 11, description = "Default allow LAN IPv6 to any rule", ip_protocol = "inet6" }
    internal_ipv4         = { interface = local.interface.internal, sequence = 111 }
    internal_ipv6         = { interface = local.interface.internal, sequence = 112, ip_protocol = "inet6" }
    management_ipv4       = { interface = local.interface.management, sequence = 211 }
    camera_ipv4           = { interface = local.interface.camera, sequence = 311 }
    virtual_machines_ipv4 = { interface = local.interface.virtual_machines, sequence = 411 }
    office_ipv4           = { interface = local.interface.office, sequence = 511 }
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
  firewall_rules   = local.firewall_rules
  dnsmasq_hosts    = local.dnsmasq_hosts
  unbound_forwards = local.unbound_forwards

  # Resolves every name under the domain to the internal Envoy gateway.
  internal_wildcard = {
    domain = "jacob-williams.me"
    server = "10.0.40.3"
  }
}
