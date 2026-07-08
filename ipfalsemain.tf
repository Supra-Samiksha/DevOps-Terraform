provider "aws" {
  region = "ap-south-1"
}

resource "aws_instance" "web" {
  ami                         = "ami-01a18c38ece67e620"
  instance_type               = "t3.micro"
  associate_public_ip_address = false

  tags = {
    Name = "web-server"
  }
}