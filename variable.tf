# Provider region vraible

variable "aws_region" {
  description = "The AWS region to deploy resources in"
  type        = string
  default     = "eu-west-2" # Optional default value
}

# Network variables

variable "vpc_prod_eas_uk_001" {
description = "All network values"
type = object({
    cidr_block = string
    instance_tenancy = string
    tags = map(string)
})
}


# We can use list 
variable "subnets" {
  description = "List of subnet configurations"
  type = list(object({
    name              = string
    cidr_block        = string
    availability_zone = string
    tags              = map(string)
  }))
}

# using object for nacl
# using object for nacl

variable "vpc_prod_eas_uk_acl_001" {
  description = "NACL configuration including name tag and rules"
  type = object({
    name          = string                 # the Name tag for AWS Console

    ingress_rules = list(object({
      rule_no    = number
      action     = string                  # "allow" or "deny"
      cidr_block = string
      protocol   = string                  # "-1" (all) or protocol number as string
      from_port  = number
      to_port    = number
    }))
    egress_rules = list(object({
      rule_no    = number
      action     = string
      cidr_block = string
      protocol   = string
      from_port  = number
      to_port    = number
    }))
  })
}
variable "SecurityGroups" {
  description = "List of secutity groups configurations"
  type = list(object({
    name = string
    description = string
    
    ingress = list(object({
      description = string
      from_port   = number
      to_port     = number
      protocol    = string
      cidr_blocks = list(string)
    }))

    egress = list(object({
      description = string
      from_port   = number
      to_port     = number
      protocol    = string
      cidr_blocks = list(string)
    }))
  }))
}



#VM

variable "prod_eas_uk_mysql" {
description = "All VM values"
type = object({
    ami = string
    instance_type = string
    associate_public_ip_address = bool
    tags = map(string)
})
}






