# Secrets are generated here and stored encrypted in SSM Parameter Store.
# Ansible on the controller reads them at deploy time; nothing goes into Git.

resource "random_password" "grafana_admin" {
  length  = 24
  special = false
}

resource "random_password" "grafana_reviewer" {
  length  = 20
  special = false
}

resource "aws_ssm_parameter" "tunnel_token" {
  name  = "/devops/cloudflare/tunnel-token"
  type  = "SecureString"
  value = data.cloudflare_zero_trust_tunnel_cloudflared_token.monitoring.token
}

resource "aws_ssm_parameter" "grafana_admin_password" {
  name  = "/devops/grafana/admin-password"
  type  = "SecureString"
  value = random_password.grafana_admin.result
}

resource "aws_ssm_parameter" "grafana_reviewer_password" {
  name  = "/devops/grafana/reviewer-password"
  type  = "SecureString"
  value = random_password.grafana_reviewer.result
}

output "grafana_admin_password" {
  value     = random_password.grafana_admin.result
  sensitive = true
}

output "grafana_reviewer_password" {
  value     = random_password.grafana_reviewer.result
  sensitive = true
}
