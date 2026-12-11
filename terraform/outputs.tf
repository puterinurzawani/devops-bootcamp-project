output "web_public_ip" {
  value = aws_eip.web.public_ip
}

output "ecr_repository_url" {
  value = aws_ecr_repository.app.repository_url
}

output "ssm_web" {
  value = "aws ssm start-session --target ${aws_instance.web.id}"
}

output "ssm_controller" {
  value = "aws ssm start-session --target ${aws_instance.controller.id}"
}

output "ssm_monitoring" {
  value = "aws ssm start-session --target ${aws_instance.monitoring.id}"
}
