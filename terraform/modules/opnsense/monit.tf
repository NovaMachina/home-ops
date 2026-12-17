# Monit (Services > Monit). These are the stock OPNsense checks; Monit itself is
# disabled. Credentials and the M/Monit URL are left unset, which keeps
# whatever is on the firewall.

locals {
  monit_tests = {
    changed_status     = { name = "ChangedStatus", type = "ProgramStatus", condition = "changed status" }
    cpu_usage          = { name = "CPUUsage", type = "SystemResource", condition = "cpu usage is greater than 75%" }
    load_avg_1         = { name = "LoadAvg1", type = "SystemResource", condition = "loadavg (1min) is greater than 8" }
    load_avg_5         = { name = "LoadAvg5", type = "SystemResource", condition = "loadavg (5min) is greater than 6" }
    load_avg_15        = { name = "LoadAvg15", type = "SystemResource", condition = "loadavg (15min) is greater than 4" }
    memory_usage       = { name = "MemoryUsage", type = "SystemResource", condition = "memory usage is greater than 75%" }
    network_link       = { name = "NetworkLink", type = "NetworkInterface", condition = "link down" }
    network_saturation = { name = "NetworkSaturation", type = "NetworkInterface", condition = "saturation is greater than 75%" }
    non_zero_status    = { name = "NonZeroStatus", type = "ProgramStatus", condition = "status != 0" }
    ping               = { name = "Ping", type = "NetworkPing", condition = "failed ping" }
    space_usage        = { name = "SpaceUsage", type = "SpaceUsage", condition = "space usage is greater than 75%" }
  }

  monit_services = {
    host = {
      name  = "$HOST", type = "system", enabled = true, path = ""
      tests = ["cpu_usage", "load_avg_1", "load_avg_5", "memory_usage"]
    }
    root_fs = {
      name  = "RootFs", type = "filesystem", enabled = true, path = "/"
      tests = ["space_usage"]
    }
    carp_status_change = {
      name  = "carp_status_change", type = "custom", enabled = false
      path  = "/usr/local/opnsense/scripts/monit/carp_status.php"
      tests = ["changed_status"]
    }
    gateway_alert = {
      name  = "gateway_alert", type = "custom", enabled = false
      path  = "/usr/local/opnsense/scripts/monit/gateway_alert.php"
      tests = ["non_zero_status"]
    }
  }
}

resource "opnsense_monit_settings" "this" {
  enabled          = false
  interval         = 120
  start_delay      = 120
  httpd_enabled    = false
  httpd_port       = 2812
  httpd_username   = "root"
  mail_servers     = ["127.0.0.1"]
  mail_port        = 25
  mail_ssl         = false
  mail_ssl_verify  = true
  mail_ssl_version = "auto"
  mmonit_timeout   = 5
}

resource "opnsense_monit_alert" "default" {
  enabled   = false
  recipient = "root@localhost.local"
}

resource "opnsense_monit_test" "this" {
  for_each = local.monit_tests

  name      = each.value.name
  type      = each.value.type
  action    = "alert"
  condition = each.value.condition
}

resource "opnsense_monit_service" "this" {
  for_each = local.monit_services

  name    = each.value.name
  type    = each.value.type
  enabled = each.value.enabled
  path    = each.value.path
  tests   = [for t in each.value.tests : opnsense_monit_test.this[t].id]
}
