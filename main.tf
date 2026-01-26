
############################
# 1) VPC
############################

resource "aws_vpc" "vpc_prod_eas_uk_001" {
  cidr_block       = var.vpc_prod_eas_uk_001.cidr_block
  instance_tenancy = var.vpc_prod_eas_uk_001.instance_tenancy
  tags             = var.vpc_prod_eas_uk_001.tags
}

############################
# 2) Subnets (create from list)
############################

# Create ALL subnets provided in var.subnets
resource "aws_subnet" "subnet" {
  for_each = { for s in var.subnets : s.name => s }

  vpc_id            = aws_vpc.vpc_prod_eas_uk_001.id
  cidr_block        = each.value.cidr_block
  availability_zone = each.value.availability_zone

  # Preserve your provided tags and also stamp the Name to match the key
  tags = merge(each.value.tags, { Name = each.key })
}

# Convenience locals to reference specific subnets by name
locals {
  private_subnet_name = "prod-eas-uk-private-001-subnet"
  public_subnet_name  = "prod-eas-uk-public-001-subnet"
}

############################
# 3) Network ACL (NACL)
############################

resource "aws_network_acl" "vpc_prod_eas_uk_acl_001" {
  vpc_id = aws_vpc.vpc_prod_eas_uk_001.id

  # Ingress rules from variable object (list)
  dynamic "ingress" {
    for_each = var.vpc_prod_eas_uk_acl_001.ingress_rules
    content {
      rule_no    = ingress.value.rule_no
      action     = ingress.value.action       # "allow" or "deny"
      cidr_block = ingress.value.cidr_block
      protocol   = ingress.value.protocol
      from_port  = ingress.value.from_port
      to_port    = ingress.value.to_port
    }
  }

  # Egress rules from variable object (list)
  dynamic "egress" {
    for_each = var.vpc_prod_eas_uk_acl_001.egress_rules
    content {
      rule_no    = egress.value.rule_no
      action     = egress.value.action
      cidr_block = egress.value.cidr_block
      protocol   = egress.value.protocol
      from_port  = egress.value.from_port
      to_port    = egress.value.to_port
    }
  }

  tags = {
    Name = var.vpc_prod_eas_uk_acl_001.name
  }
}

# Associate the NACL to all subnets created above (or filter if you only want some)
resource "aws_network_acl_association" "nacl_assoc" {
  for_each       = aws_subnet.subnet
  subnet_id      = each.value.id
  network_acl_id = aws_network_acl.vpc_prod_eas_uk_acl_001.id
}

############################
# 4) Security Groups (list of objects)
############################

resource "aws_security_group" "sg" {
  for_each = { for sg in var.SecurityGroups : sg.name => sg }

  name        = each.value.name
  description = each.value.description
  vpc_id      = aws_vpc.vpc_prod_eas_uk_001.id

  # Ingress rules
  dynamic "ingress" {
    for_each = each.value.ingress
    content {
      description = ingress.value.description
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
    }
  }

  # Egress rules
  dynamic "egress" {
    for_each = each.value.egress
    content {
      description = egress.value.description
      from_port   = egress.value.from_port
      to_port     = egress.value.to_port
      protocol    = egress.value.protocol
      cidr_blocks = egress.value.cidr_blocks
    }
  }

  tags = {
    Name = each.key
  }
}

############################
# 5) EC2 Instance
############################

resource "aws_instance" "prod_eas_uk_mysql" {
  ami                         = var.prod_eas_uk_mysql.ami
  instance_type               = var.prod_eas_uk_mysql.instance_type
  subnet_id                   = aws_subnet.subnet[local.private_subnet_name].id
  associate_public_ip_address = var.prod_eas_uk_mysql.associate_public_ip_address

  # Security groups created via for_each → index by SG name
  vpc_security_group_ids = [
    aws_security_group.sg["prod_mysql"].id,
    aws_security_group.sg["prod_ssh"].id,
  ]

  tags = var.prod_eas_uk_mysql.tags
}

############################
# 6) S3 Bucket (no deprecation warnings)
############################
/*
# Basic bucket
resource "aws_s3_bucket" "vpc_prod_eas_uk_001_sftp" {
  bucket = "vpc-prod-eas-uk-001-sftp"  # must be globally unique
  tags = {
    Name = "vpc-prod-eas-uk-001-sftp"
  }
}

# Enable versioning (separate resource is the modern pattern)
resource "aws_s3_bucket_versioning" "vpc_prod_eas_uk_001_sftp" {
  bucket = "vpc-prod-eas-uk-001-sftp-burhan-1234"

  versioning_configuration {
    status = "Enabled"
  }
}

# Server-side encryption (modern separate resource to avoid deprecation warning)
resource "aws_s3_bucket_server_side_encryption_configuration" "vpc_prod_eas_uk_001_sftp" {
  bucket = "vpc-prod-eas-uk-001-sftp.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
*/
