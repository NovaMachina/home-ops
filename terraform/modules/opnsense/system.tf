# System-wide logging and certificate trust settings.

resource "opnsense_syslog_settings" "this" {
  enabled       = true
  log_local     = true
  max_file_size = 0
  max_preserve  = 31
}

resource "opnsense_trust_settings" "this" {
  enable_config_constraints = false
  enable_legacy_sect        = true
  fetch_crls                = false
  install_crls              = false
  store_intermediate_certs  = false
}
