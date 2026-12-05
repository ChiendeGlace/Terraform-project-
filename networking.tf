/*
VPC 10.0.0.0/16
│
├── Public-A      10.0.1.0/24
├── Public-B      10.0.2.0/24
│
├── Private-App-A 10.0.11.0/24
└── Private-App-B 10.0.12.0/24
│
├── IGW
└── Public Route Table
*/


# The main vpc of the project 
resource "aws_vpc" "main" {

  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "tt-vpc"
  }

}






### SUBNETS FOR THE APPLICATION LOAD BALANCER 
# Subnet named public, automatically assigns public address to the resources created inside of it 
resource "aws_subnet" "public_a" {
  vpc_id = aws_vpc.main.id

  cidr_block = "10.0.1.0/24"

  availability_zone = "us-east-1a"

  map_public_ip_on_launch = true
}

# Subnet named public, automatically assigns public address to the resources created inside of it 
resource "aws_subnet" "public_b" {
  vpc_id = aws_vpc.main.id

  cidr_block = "10.0.2.0/24"

  availability_zone = "us-east-1b"

  map_public_ip_on_launch = true
}

# Internet gateway 
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
}

# Default route 
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"

    gateway_id = aws_internet_gateway.igw.id
  }
}

# Internet gateway and default route in itself don't do anything if there are not associated with a specific subnet
resource "aws_route_table_association" "public_a" {

  subnet_id = aws_subnet.public_a.id

  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_b" {

  subnet_id = aws_subnet.public_b.id

  route_table_id = aws_route_table.public.id
}


### PRIVATE SUBNETS FOR THE AUTO SCALING GROUPS 
resource "aws_subnet" "private_app_a" {

  vpc_id = aws_vpc.main.id

  cidr_block = "10.0.11.0/24"

  availability_zone = "us-east-1a"

  tags = {
    Name = "private-app-a"
  }
}

resource "aws_subnet" "private_app_b" {

  vpc_id = aws_vpc.main.id

  cidr_block = "10.0.12.0/24"

  availability_zone = "us-east-1b"

  tags = {
    Name = "private-app-b"
  }
}

# GIVING PRIVATE SUBNETS ACCESS TO THE INTERNET 
resource "aws_eip" "nat" {
  domain = "vpc"
}
resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public_a.id
}
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"

    nat_gateway_id = aws_nat_gateway.main.id
  }
}
resource "aws_route_table_association" "private_app_a" {
  subnet_id      = aws_subnet.private_app_a.id
  route_table_id = aws_route_table.private.id
}
resource "aws_route_table_association" "private_app_b" {
  subnet_id      = aws_subnet.private_app_b.id
  route_table_id = aws_route_table.private.id
}

### PRIVATE SUBNETS FOR THE DATABASES
resource "aws_subnet" "private_db_a" {

  vpc_id = aws_vpc.main.id

  cidr_block = "10.0.21.0/24"

  availability_zone = "us-east-1a"

  tags = {
    Name = "private-db-a"
  }
}

resource "aws_subnet" "private_db_b" {

  vpc_id = aws_vpc.main.id

  cidr_block = "10.0.22.0/24"

  availability_zone = "us-east-1b"

  tags = {
    Name = "private-db-b"
  }
}

# RDS requires subnet group 
resource "aws_db_subnet_group" "main" {

  name = "db-subnet-group"

  subnet_ids = [
    aws_subnet.private_db_a.id,
    aws_subnet.private_db_b.id
  ]

}