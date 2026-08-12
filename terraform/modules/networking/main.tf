data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "week9-${var.environment}-vpc"
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "week9-${var.environment}-igw"
  }
}

resource "aws_subnet" "public" {
  count                   = 2
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "week9-${var.environment}-public-${count.index}"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "week9-${var.environment}-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  count          = length(aws_subnet.public)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# --- DRIFT DETECTION DEMO (Tuesday, Slide 03) ---
# Live demo script:
#   1. `terraform apply` this as-is — SSH is restricted to var.allowed_ssh_cidr.
#   2. In the AWS console, edit this SG's inbound rule to open port 22 to 0.0.0.0/0.
#   3. Run `terraform plan` — Terraform shows the drift (console reality vs. code).
#   4. Run `terraform apply` — Terraform reverts port 22 back to the coded, safe state.
resource "aws_security_group" "app" {
  name        = "week9-${var.environment}-app-sg"
  description = "Demo SG for drift detection and app traffic"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH — restricted on purpose, this is the drift target"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "HTTP from the load balancer / demo traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "week9-${var.environment}-app-sg"
  }
}
