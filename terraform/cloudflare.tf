locals {
  domain              = "jerebu.my"
  web_hostname        = "web.${local.domain}"
  monitoring_hostname = "monitoring.${local.domain}"
}

data "cloudflare_zone" "main" {
  filter = {
    name = local.domain
  }
}

locals {
  cf_zone_id    = data.cloudflare_zone.main.id
  cf_account_id = data.cloudflare_zone.main.account.id
}

# web.jerebu.my -> web server Elastic IP, proxied through Cloudflare
resource "cloudflare_dns_record" "web" {
  zone_id = local.cf_zone_id
  name    = local.web_hostname
  type    = "A"
  content = aws_eip.web.public_ip
  proxied = true
  ttl     = 1
  comment = "Managed by Terraform: web server Elastic IP"
}

# Flexible SSL for the web server only, so the rest of the zone keeps its setting
resource "cloudflare_ruleset" "web_ssl_flexible" {
  zone_id = local.cf_zone_id
  name    = "default"
  kind    = "zone"
  phase   = "http_config_settings"

  rules = [{
    description = "Use Flexible SSL for the web server only"
    expression  = "(http.host eq \"${local.web_hostname}\")"
    action      = "set_config"
    action_parameters = {
      ssl = "flexible"
    }
    enabled = true
  }]
}

# Remotely managed tunnel for Grafana on the private monitoring server
resource "cloudflare_zero_trust_tunnel_cloudflared" "monitoring" {
  account_id = local.cf_account_id
  name       = "devops-monitoring-tunnel"
  config_src = "cloudflare"
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "monitoring" {
  account_id = local.cf_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.monitoring.id

  config = {
    ingress = [
      {
        hostname = local.monitoring_hostname
        service  = "http://grafana:3000"
      },
      {
        service = "http_status:404"
      }
    ]
  }
}

data "cloudflare_zero_trust_tunnel_cloudflared_token" "monitoring" {
  account_id = local.cf_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.monitoring.id
}

# monitoring.jerebu.my -> tunnel (no inbound port on the monitoring server)
resource "cloudflare_dns_record" "monitoring" {
  zone_id = local.cf_zone_id
  name    = local.monitoring_hostname
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.monitoring.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1
  comment = "Managed by Terraform: Cloudflare Tunnel to Grafana"
}

# docs.jerebu.my -> GitHub Pages. DNS only, so GitHub can issue its own certificate.
resource "cloudflare_dns_record" "docs" {
  zone_id = local.cf_zone_id
  name    = "docs.${local.domain}"
  type    = "CNAME"
  content = "puterinurzawani.github.io"
  proxied = false
  ttl     = 1
  comment = "Managed by Terraform: GitHub Pages documentation site"
}
