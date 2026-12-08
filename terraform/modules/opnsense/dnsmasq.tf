# Dnsmasq static hosts (Services > Dnsmasq DNS & DHCP > Hosts).
#
# The provider only manages hosts, so ranges, options and general settings are
# still set in the UI.

resource "opnsense_dnsmasq_host" "this" {
  for_each = var.dnsmasq_hosts

  hostname           = each.value.hostname
  ip_addresses       = [each.value.ip]
  hardware_addresses = [each.value.mac]
  client_id          = each.value.client_id
}
