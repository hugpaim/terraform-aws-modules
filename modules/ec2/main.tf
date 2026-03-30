cat > modules/ec2/main.tf << 'EOF'
locals {
  tags = merge(var.tags, {
    Module    = "ec2"
    ManagedBy = "terraform"
  })
}

resource "aws_security_group" "this" {
  name        = "${var.name}-sg"
  description = "Security group for ${var.name}"
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = var.ingress_rules
    content {
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
      description = ingress.value.description
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = merge(local.tags, { Name = "${var.name}-sg" })
}

resource "aws_key_pair" "this" {
  count      = var.public_key != "" ? 1 : 0
  key_name   = "${var.name}-key"
  public_key = var.public_key
  tags       = local.tags
}

resource "aws_instance" "this" {
  ami                    = var.ami
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  key_name               = var.public_key != "" ? aws_key_pair.this[0].key_name : var.key_name
  vpc_security_group_ids = [aws_security_group.this.id]
  iam_instance_profile   = var.iam_instance_profile
  user_data              = var.user_data_script != "" ? var.user_data_script : null
  monitoring             = var.detailed_monitoring

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = "gp3"
    delete_on_termination = true
    encrypted             = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  tags = merge(local.tags, { Name = var.name })

  lifecycle {
    ignore_changes = [ami]
  }
}
EOF
