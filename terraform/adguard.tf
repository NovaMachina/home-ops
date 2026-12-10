# AdGuard Home inventory. See modules/adguard for how each entry is applied.

locals {
  adguard_blocklists = {
    adguard_dns = {
      name = "AdGuard DNS filter"
      url  = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_1.txt"
    }
    adaway = {
      name = "AdAway Default Blocklist"
      url  = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_2.txt"
    }
  }

  # Exempts the 10.0.20.0/24 network from all filtering.
  adguard_user_rules = [
    "@@||*^$client=10.0.20.0/24"
  ]

  # Unbound already resolves the internal wildcard, so none are needed yet.
  adguard_rewrites = {}

  # Persistent clients, keyed by identifier. Example:
  #   kids_tablet = { name = "Kids tablet", ids = ["10.0.0.50"], blocked_services = ["youtube"] }
  adguard_clients = {}
}

module "adguard" {
  source = "./modules/adguard"

  # Unbound answers on loopback; AdGuard owns port 53 on OPNsense.
  upstream_dns = ["127.0.0.1:5353", "[::1]:5353"]

  # Every OPNsense interface address plus loopback, as AdGuard's setup wizard
  # configured them.
  bootstrap_dns = ["10.0.0.1", "10.0.10.1", "10.0.20.1", "10.0.30.1", "10.0.40.1", "10.0.50.1", "10.0.60.1", "[::1]"]

  dnssec_enabled = true

  blocklists = local.adguard_blocklists
  user_rules = local.adguard_user_rules
  rewrites   = local.adguard_rewrites
  clients    = local.adguard_clients
}
