# Dnsmasq DNS & DHCP (Services > Dnsmasq DNS & DHCP).

resource "opnsense_dnsmasq_settings" "this" {
  enabled                  = true
  interfaces               = var.dnsmasq_interfaces
  strict_interface_binding = false

  dhcp = {
    authoritative    = false
    default_fw_rules = true
    enable_ra        = false
    fqdn             = true
    host_ping        = true
    local            = true
  }

  dns = {
    port     = 53053 # Unbound forwards home.arpa here
    no_ident = true
  }
}

resource "opnsense_dnsmasq_range" "this" {
  for_each = var.dnsmasq_ranges

  interface     = each.value.interface
  start_address = each.value.start
  end_address   = each.value.end
  constructor   = each.value.constructor
  domain        = each.value.domain
}

resource "opnsense_dnsmasq_host" "this" {
  for_each = var.dnsmasq_hosts

  hostname           = each.value.hostname
  ip_addresses       = [each.value.ip]
  hardware_addresses = [each.value.mac]
  client_id          = each.value.client_id
}
