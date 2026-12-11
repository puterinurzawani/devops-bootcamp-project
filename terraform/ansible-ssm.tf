data "aws_caller_identity" "current" {}

# Bucket used by the Ansible aws_ssm connection plugin to transfer modules
resource "aws_s3_bucket" "ansible_ssm" {
  bucket        = "devops-ansible-ssm-puteri"
  force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "ansible_ssm" {
  bucket                  = aws_s3_bucket.ansible_ssm.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Controller may only open SSM sessions to the web and monitoring servers
resource "aws_iam_role_policy" "controller_ansible" {
  name = "devops-controller-ansible-ssm"
  role = aws_iam_role.server["controller"].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = ["ssm:StartSession"]
        Resource = [
          aws_instance.web.arn,
          aws_instance.monitoring.arn,
          "arn:aws:ssm:ap-southeast-1:${data.aws_caller_identity.current.account_id}:document/SSM-SessionManagerRunShell"
        ]
      },
      {
        Effect   = "Allow"
        Action   = ["ssm:TerminateSession", "ssm:ResumeSession"]
        Resource = "arn:aws:ssm:*:*:session/$${aws:userid}-*"
      },
      {
        Effect   = "Allow"
        Action   = ["s3:ListBucket", "s3:GetBucketLocation"]
        Resource = aws_s3_bucket.ansible_ssm.arn
      },
      {
        Effect   = "Allow"
        Action   = ["s3:PutObject", "s3:GetObject", "s3:DeleteObject"]
        Resource = "${aws_s3_bucket.ansible_ssm.arn}/*"
      }
    ]
  })
}

output "ansible_ssm_bucket" {
  value = aws_s3_bucket.ansible_ssm.bucket
}

# Controller may list instances for the aws_ec2 dynamic inventory (read only)
resource "aws_iam_role_policy" "controller_inventory" {
  name = "devops-controller-ec2-describe"
  role = aws_iam_role.server["controller"].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["ec2:DescribeInstances"]
        Resource = "*"
      }
    ]
  })
}
