
# Creates the overall VPC
resource "aws_vpc" "supernet" {
  cidr_block = var.supernet
}

# Creates the public subnet 1
resource "aws_subnet" "public_subnet_1" {
  vpc_id                  = aws_vpc.supernet.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1a"
}

# Creates the public subnet 2
resource "aws_subnet" "public_subnet_2" {
  vpc_id                  = aws_vpc.supernet.id
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1b"
}

# Creates the private subnet 1
resource "aws_subnet" "private_subnet_1" {
  vpc_id            = aws_vpc.supernet.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "us-east-1a"
}

# Creates the private subnet 2
resource "aws_subnet" "private_subnet_2" {
  vpc_id            = aws_vpc.supernet.id
  cidr_block        = "10.0.4.0/24"
  availability_zone = "us-east-1b"
}


########################################################################
######################### Public Subnet Section ########################
########################################################################

# Creates the Internet Gateway (IGW)
resource "aws_internet_gateway" "public_igw" {
  vpc_id = aws_vpc.supernet.id
}


# Creates the public route table
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.supernet.id
}

# Creates the default route for the public route table
resource "aws_route" "public_default_route" {
  route_table_id         = aws_route_table.public_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.public_igw.id
}

# Associates the public route table to the public subnet
resource "aws_route_table_association" "public_rta_1" {
  subnet_id      = aws_subnet.public_subnet_1.id
  route_table_id = aws_route_table.public_rt.id
}

# Associates the public route table to the public subnet
resource "aws_route_table_association" "public_rta_2" {
  subnet_id      = aws_subnet.public_subnet_2.id
  route_table_id = aws_route_table.public_rt.id
}




