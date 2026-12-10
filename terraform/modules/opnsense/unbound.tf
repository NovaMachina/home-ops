# Unbound DNS (Services > Unbound DNS).
#
# The provider cannot express every field (e.g. forward descriptions, the host
# override's PTR flag), so those are still set in the UI.

# Entries with a verify_cn use DNS over TLS on port 853.
resource "opnsense_unbound_forward" "this" {
  for_each = var.unbound_forwards

  type        = each.value.verify_cn != "" ? "dot" : "query"
  domain      = each.value.domain
  server_ip   = each.value.server_ip
  server_port = each.value.server_port
  verify_cn   = each.value.verify_cn
}

resource "opnsense_unbound_host_override" "internal_wildcard" {
  hostname = "*"
  domain   = var.internal_wildcard.domain
  server   = var.internal_wildcard.server
}

# DNSBL is left out: the provider's dnsbl fields do not match the blocklist
# model this OPNsense version uses.
resource "opnsense_unbound_settings" "this" {
  general = {
    enabled                  = true
    port                     = 5353
    local_zone_type          = "transparent"
    enable_dnssec            = false
    register_ipv6_link_local = true
    register_systems_records = true
    listen_interfaces        = var.unbound_listen_interfaces
    outgoing_interfaces      = var.unbound_outgoing_interfaces
  }

  acls = {
    default_action = "allow"
  }

  forwarding = {
    enabled = false # do not forward to the system nameservers
  }

  advanced = {
    aggressive_nsec = true
    private_addresses = [
      "0.0.0.0/8",
      "10.0.0.0/8",
      "100.64.0.0/10",
      "169.254.0.0/16",
      "172.16.0.0/12",
      "192.0.2.0/24",
      "192.168.0.0/16",
      "198.18.0.0/15",
      "198.51.100.0/24",
      "203.0.113.0/24",
      "233.252.0.0/24",
      "::1/128",
      "2001:db8::/32",
      "fc00::/8",
      "fd00::/8",
      "fe80::/10",
    ]
  }
}
