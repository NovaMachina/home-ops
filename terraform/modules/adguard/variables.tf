variable "upstream_dns" {
  description = "Upstream resolvers AdGuard forwards to, in AdGuard syntax (plain, tls://, https://, or [/domain/]server)"
  type        = list(string)
}

variable "bootstrap_dns" {
  description = "Plain-IP resolvers used only to resolve the hostnames of encrypted upstreams"
  type        = list(string)
  default     = ["9.9.9.10", "149.112.112.10"]
}

variable "upstream_mode" {
  description = "How upstreams are used: load_balance, parallel or fastest_addr"
  type        = string
  default     = "load_balance"
}

variable "dnssec_enabled" {
  description = "Set the DO bit on upstream queries"
  type        = bool
  default     = false
}

variable "cache_size" {
  description = "DNS cache size in bytes"
  type        = number
  default     = 4194304
}

variable "cache_optimistic" {
  description = "Answer from expired cache entries while refreshing them"
  type        = bool
  default     = false
}

variable "blocklists" {
  description = "Filter lists, keyed by a stable identifier. Set whitelist for allowlists."
  type = map(object({
    name      = string
    url       = string
    enabled   = optional(bool, true)
    whitelist = optional(bool, false)
  }))
  default = {}
}

variable "user_rules" {
  description = "Custom filtering rules in AdGuard syntax. Replaces every rule set in the UI."
  type        = list(string)
  default     = []
}

variable "rewrites" {
  description = "DNS rewrites. The domain may be a wildcard such as *.example.com."
  type = map(object({
    domain  = string
    answer  = string
    enabled = optional(bool, true)
  }))
  default = {}
}

variable "clients" {
  description = "Persistent clients. ids accepts IPs, CIDRs, MACs and ClientIDs."
  type = map(object({
    name              = string
    ids               = set(string)
    tags              = optional(set(string))
    upstreams         = optional(list(string))
    filtering_enabled = optional(bool)
    blocked_services  = optional(set(string))
  }))
  default = {}
}
