data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720677109"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# ip privada fija en la .10, el agente de la victima apunta aqui en la fase 3
# la ip publica solo sirve para salir, el sg no deja entrar nada desde internet
resource "aws_instance" "manager" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.manager_instance_type
  subnet_id                   = aws_subnet.public.id
  private_ip                  = cidrhost(var.public_subnet_cidr, 10)
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.manager.id]
  iam_instance_profile        = aws_iam_instance_profile.manager.name
  ebs_optimized               = true

  user_data                   = file("${path.module}/../scripts/manager/install.sh")
  user_data_replace_on_change = true

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "disabled"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.manager_volume_size
    encrypted             = true
    delete_on_termination = true

    tags = {
      Name = "${var.project_name}-manager-disco"
    }
  }

  tags = {
    Name = "${var.project_name}-manager"
  }

  # sin esto el agente de ssm arranca antes de tener permisos y tarda en aparecer
  depends_on = [aws_iam_role_policy_attachment.manager_ssm]

  # que salga una ami nueva de ubuntu no tiene que recrear el manager
  lifecycle {
    ignore_changes = [ami]
  }
}
