# VLAN interfaces on the OPNsense firewall.

data "opnsense_interface" "lan" {
  device = var.lan_device
}

resource "opnsense_interfaces_vlan" "this" {
  for_each = var.vlans

  description = each.value.description
  device      = each.value.device
  parent      = data.opnsense_interface.lan.device
  priority    = 0
  tag         = each.value.tag
}

# Interface assignments and addressing (Interfaces > Assignments).
#
# Any change here runs a full interface apply on the firewall, and deleting an
# assignment also deletes the rules that reference only that interface.
resource "opnsense_interfaces_assignment" "this" {
  for_each = var.interfaces

  device           = each.value.device
  description      = each.value.description
  lock             = true
  block_bogons     = each.value.block_bogons
  block_private    = each.value.block_private
  ipv4_type        = each.value.ipv4_type
  ipv4_address     = each.value.ipv4_address
  ipv6_type        = each.value.ipv6_type
  track6_interface = each.value.track6_interface
  track6_prefix_id = each.value.track6_prefix_id

  lifecycle {
    prevent_destroy = true
  }
}
