vpc_prod_eas_uk_001 = {
      cidr_block       = "11.244.254.0/24"
      instance_tenancy = "default"


  tags = {
    Name        = "vpc-prod-eas-uk-001"
    Environment = "App/Database"
    region      = "eu-west-2"
  }
}

#subnet

subnets = [
  {
    name              = "prod-eas-uk-private-001-subnet"
    cidr_block        = "11.244.254.0/26"
    availability_zone = "eu-west-2a"
    tags = {
      Type = "Private"
    }
  },
  {
    name              = "prod-eas-uk-public-001-subnet"
    cidr_block        = "11.244.254.128/26"
    availability_zone = "eu-west-2c"
    tags = {
      Type = "Public"
    }
  }
]

#NACL

vpc_prod_eas_uk_acl_001 = {
  name = "prod-eas-uk-001-nacl"

  ingress_rules = [
    {
      rule_no    = 100
      action     = "allow"
      cidr_block = "0.0.0.0/0"
      protocol   = "-1"
      from_port  = 0
      to_port    = 0
    }
  ]

  egress_rules = [
    {
      rule_no    = 100
      action     = "allow"
      cidr_block = "0.0.0.0/0"
      protocol   = "-1"
      from_port  = 0
      to_port    = 0
    }
  ]
}

#Security Groups

# Security Groups

SecurityGroups = [
  {
    name        = "prod-sg-default"
    description = "default s.Groups"

    ingress = [
      {
        description = "all"
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]

    egress = [
      {
        description = "all"
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]
  },

  {
    name        = "prod_mysql"
    description = "prod_mysql"

    ingress = [
      {
        description = "mysql"
        from_port   = 3306
        to_port     = 3306
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]

    egress = [
      {
        description = "all"
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]
  },

  {
    name        = "prod_ssh"
    description = "prod_ssh"

    ingress = [
      {
        description = "ssh"
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]

    egress = [
      {
        description = "all"
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]
  },

  {
    name        = "ssh_http"
    description = "ssh_http"

    ingress = [
      {
        description = "ssh"
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      },
      {
        description = "https"
        from_port   = 443
        to_port     = 443
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]

    egress = [
      {
        description = "all"
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]
  },

  {
    name        = "prod_https"
    description = "prod_https"

    ingress = [
      {
        description = "https"
        from_port   = 443
        to_port     = 443
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]

    egress = [
      {
        description = "all"
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]
  }
]


#VM

prod_eas_uk_mysql = {
  ami = "ami-0e5f882be1900e43b"
  instance_type = "t3.micro"
  associate_public_ip_address = false
  tags = {
    Name        = "prod_eas_uk_mysql"
    Environment = "Test"
    
  }
}



