provider "aws" {
  region  = "ap-northeast-1"
  profile = "CHURA_DATA"
}

resource "aws_vpc" "terraform_main" {
  cidr_block = "10.5.0.0/16"

  tags = {
    Name = "terraform-main"
  }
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

  tags = {
    Name = "terraform-public-route-table"
  }
}

resource "aws_subnet" "terraform_public_subnet" {
  vpc_id                  = aws_vpc.terraform_main.id
  cidr_block              = "10.5.1.0/24"
  availability_zone       = "ap-northeast-1a"
  map_public_ip_on_launch = true
}

resource "aws_subnet" "terraform_private_subnet" {
  vpc_id            = aws_vpc.terraform_main.id
  cidr_block        = "10.5.2.0/24"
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

  tags = {
    Name = "terraform-private-sg"
  }
}

resource "aws_instance" "terraform_team-a-bastion" {
  ami                    = "ami-0a21e01face015dd9" # Replace with the latest Amazon Linux 2 LTS AMI ID
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.terraform_public_subnet.id
  vpc_security_group_ids = [aws_security_group.terraform_bastion_sg.id]
  key_name               = "intern-team-a" # Replace with your SSH key name

  tags = {
    Name = "team-a-bastion"
  }
}

resource "aws_instance" "terraform_team-a-core" {
  ami                    = "ami-0a21e01face015dd9" # Replace with the latest Amazon Linux 2 LTS AMI ID
  instance_type          = "t2.medium"
  subnet_id              = aws_subnet.terraform_private_subnet.id
  vpc_security_group_ids = [aws_security_group.terraform_private_sg.id]
  key_name               = "intern-team-a" # Replace with your SSH key name

  root_block_device {
    volume_type = "gp2"
    volume_size = 20
  }

  tags = {
    Name = "team-a-core"
  }
}
resource "aws_eip" "nat_eip" {
  vpc = true

  tags = {
    Name = "terraform-nat-eip"
  }
}

resource "aws_nat_gateway" "nat_gw" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.terraform_public_subnet.id

  tags = {
    Name = "terraform-nat-gateway"
  }
}

resource "aws_route_table" "private_route_table" {
  vpc_id = aws_vpc.terraform_main.id


  route {
    cidr_block = "10.0.0.0/16"
    gateway_id = aws_vpc_peering_connection.main_vpc_peering_mysql.id
  }

  route {
    cidr_block = "10.1.0.0/16"
    gateway_id = aws_vpc_peering_connection.main_vpc_peering_postgres.id
  }

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_gw.id
  }

  tags = {
    Name = "terraform-private-route-table"
  }
}

resource "aws_route_table_association" "private_subnet_association" {
  subnet_id      = aws_subnet.terraform_private_subnet.id
  route_table_id = aws_route_table.private_route_table.id
}


resource "aws_vpc_peering_connection" "main_vpc_peering_mysql" {
  vpc_id      = aws_vpc.terraform_main.id
  peer_vpc_id = "vpc-047b086f160019bb5" # Replace with the actual VPC ID of the existing VPC
  auto_accept = true

  tags = {
    Name = "peering-to-mysql-bastion-vpc"
  }
}
#
#resource "aws_route" "peer_to_mysql_bastion" {
#  route_table_id            = aws_route_table.terraform_public_route_table.id
#  destination_cidr_block    = "10.0.0.0/16" # Replace with the CIDR block of the existing VPC
#  vpc_peering_connection_id = aws_vpc_peering_connection.main_vpc_peering_mysql.id
#}

resource "aws_vpc_peering_connection" "main_vpc_peering_postgres" {
  vpc_id      = aws_vpc.terraform_main.id
  peer_vpc_id = "vpc-0de1d44e4ad2b2b5d" # Replace with the actual VPC ID of the existing VPC
  auto_accept = true

  tags = {
    Name = "connection-to-postgres-bastion-vpc"
  }
}

#resource "aws_route" "peer_to_postgres_bastion" {
#  route_table_id            = aws_route_table.terraform_public_route_table.id
#  destination_cidr_block    = "10.1.0.0/16" # Replace with the CIDR block of the existing VPC
#  vpc_peering_connection_id = aws_vpc_peering_connection.main_vpc_peering_postgres.id
#}

resource "aws_vpc_endpoint" "terraform_s3_endpoint" {
  vpc_id            = aws_vpc.terraform_main.id
  service_name      = "com.amazonaws.ap-northeast-1.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private_route_table.id]

  tags = {
    Name = "terraform-s3-endpoint"
  }
}
