terraform {
  backend "s3" {
    bucket = "turbo-aws-project-lap001-2026"
    key    = "terraform.tfstate"
    region = "eu-west-2"
    dynamodb_table = "terraform-lock"
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# 1. 定義 VPC
resource "aws_vpc" "main_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "lap2-vpc"
  }
}

# 2. 定義 Public Subnet (WordPress 用)
resource "aws_subnet" "public_sub" {
  vpc_id            = aws_vpc.main_vpc.id
  cidr_block        = "10.0.1.0/24"
  map_public_ip_on_launch = true # 呢個好重要，等部機一出世就有 Public IP
  tags = {
    Name = "public-subnet"
  }
}

# 3. 定義 Private Subnet (Database 用)
resource "aws_subnet" "private_sub" {
  vpc_id     = aws_vpc.main_vpc.id
  cidr_block = "10.0.2.0/24"
  tags = {
    Name = "private-subnet"
  }
}

# 4. Internet Gateway (出口)
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main_vpc.id
}

# 5. Route Table (路牌)
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

# 6. 將 Route Table 駁埋去 Public Subnet
resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_sub.id
  route_table_id = aws_route_table.public_rt.id
}

