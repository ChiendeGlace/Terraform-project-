# Multiple resources need one secruity group ALB will receive traffic from the internet
resource "aws_security_group" "alb" {
  name        = "alb-sg"
  description = "Application Load Balancer SG"

  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]

  }

  egress {
    from_port = 0
    to_port   = 0
    protocol  = "-1"

    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2 instances inside the private subnet will only receive traffic from the Application Load Balancer 
resource "aws_security_group" "web" {
  name        = "web-sg"
  description = "Web Sercers SG"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port = 80
    to_port   = 80

    protocol = "tcp"

    security_groups = [
      aws_security_group.alb.id
    ]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }


}

# DB security group
resource "aws_security_group" "db" {
  name        = "db-sg"
  description = "Database SG"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port = 5432
    to_port   = 5432
    protocol  = "tcp"

    security_groups = [aws_security_group.web.id]
  }
}