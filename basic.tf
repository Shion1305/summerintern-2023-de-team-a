provider "aws" {
  region = "ap-northeast-1"
}

resource "aws_vpc" "terraform_main" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_internet_gateway" "terraform_igw" {
  vpc_id = aws_vpc.terraform_main.id
}

resource "aws_route_table" "terraform_public_route_table" {
  vpc_id = aws_vpc.terraform_main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.terraform_igw.id
  }
}

resource "aws_subnet" "terraform_public_subnet" {
  vpc_id                  = aws_vpc.terraform_main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-northeast-1a"
  map_public_ip_on_launch = true
}

resource "aws_subnet" "terraform_private_subnet" {
  vpc_id            = aws_vpc.terraform_main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "ap-northeast-1a"
}

resource "aws_route_table_association" "terraform_public_subnet_association" {
  subnet_id      = aws_subnet.terraform_public_subnet.id
  route_table_id = aws_route_table.terraform_public_route_table.id
}

resource "aws_security_group" "terraform_bastion_sg" {
  vpc_id = aws_vpc.terraform_main.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "terraform_private_sg" {
  vpc_id = aws_vpc.terraform_main.id

  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.terraform_bastion_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "terraform_team-a-bastion" {
  ami                    = "ami-0a21e01face015dd9" # Replace with the latest Amazon Linux 2 LTS AMI ID
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.terraform_public_subnet.id
  vpc_security_group_ids = [aws_security_group.terraform_bastion_sg.id]
  key_name               = "intern-team-a" # Replace with your SSH key name
}

resource "aws_instance" "terraform_team-a-core" {
  ami                    = "ami-0a21e01face015dd9" # Replace with the latest Amazon Linux 2 LTS AMI ID
  instance_type          = "t2.medium"
  subnet_id              = aws_subnet.terraform_private_subnet.id
  vpc_security_group_ids = [aws_security_group.terraform_private_sg.id]
  key_name               = "intern-team-a" # Replace with your SSH key name
}