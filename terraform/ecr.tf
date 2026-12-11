resource "aws_ecr_repository" "app" {
  name                 = "devops-bootcamp/final-project-puteri"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }
}
