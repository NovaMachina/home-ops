# AdGuard Home (Settings > DNS settings, Filters, Clients).

# adguard_config is a singleton: only the blocks set here are managed.
resource "adguard_config" "this" {
  dns = {
    upstream_dns     = var.upstream_dns
    bootstrap_dns    = var.bootstrap_dns
    upstream_mode    = var.upstream_mode
    dnssec_enabled   = var.dnssec_enabled
    cache_enabled    = true
    cache_size       = var.cache_size
    cache_optimistic = var.cache_optimistic

    # Reverse lookups for private addresses go to Unbound. This is a literal
    # because the provider's validator rejects it when it comes from a variable.
    use_private_ptr_resolvers = true
    local_ptr_upstreams       = ["127.0.0.1:5353"]
  }

  querylog = {
    ignored_enabled = false
  }

  stats = {
    ignored_enabled = false
  }

  filtering = {
    enabled = true
  }
}

resource "adguard_list_filter" "this" {
  for_each = var.blocklists

  name      = each.value.name
  url       = each.value.url
  enabled   = each.value.enabled
  whitelist = each.value.whitelist
}

# The provider has no per-rule resource; this one owns the whole list.
resource "adguard_user_rules" "this" {
  count = length(var.user_rules) > 0 ? 1 : 0

  rules = var.user_rules
}

resource "adguard_rewrite" "this" {
  for_each = var.rewrites

  domain  = each.value.domain
  answer  = each.value.answer
  enabled = each.value.enabled
}

resource "adguard_client" "this" {
  for_each = var.clients

  name              = each.value.name
  ids               = each.value.ids
  tags              = each.value.tags
  upstreams         = each.value.upstreams
  filtering_enabled = each.value.filtering_enabled
  blocked_services  = each.value.blocked_services
}
