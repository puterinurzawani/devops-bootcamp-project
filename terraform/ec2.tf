data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

resource "aws_instance" "web" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public.id
  private_ip             = "10.0.0.5"
  vpc_security_group_ids = [aws_security_group.public.id]
  iam_instance_profile   = aws_iam_instance_profile.server["web"].name
  tags                   = { Name = "devops-web-server" }
}

resource "aws_eip" "web" {
  instance   = aws_instance.web.id
  domain     = "vpc"
  tags       = { Name = "devops-web-eip" }
  depends_on = [aws_internet_gateway.main]
}

resource "aws_instance" "controller" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.private.id
  private_ip                  = "10.0.0.135"
  vpc_security_group_ids      = [aws_security_group.private.id]
  iam_instance_profile        = aws_iam_instance_profile.server["controller"].name
  user_data                   = file("${path.module}/controller-userdata.sh")
  user_data_replace_on_change = true
  tags                        = { Name = "devops-ansible-controller" }
  depends_on                  = [aws_route_table_association.private]
}

resource "aws_instance" "monitoring" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.small"
  subnet_id              = aws_subnet.private.id
  private_ip             = "10.0.0.136"
  vpc_security_group_ids = [aws_security_group.private.id]
  iam_instance_profile   = aws_iam_instance_profile.server["monitoring"].name
  tags                   = { Name = "devops-monitoring-server" }
  depends_on             = [aws_route_table_association.private]
}
