resource "aws_key_pair" "EcommerceEc2_ssh" {
  key_name   = "dev_key_v2"
  public_key = file("C:/Users/55khi/.ssh/mykey_clean.pub")
}

data "aws_ami" "latest_amz_linux" {
  owners      = ["amazon"]
  most_recent = true
  filter {
    name   = "name"
    values = ["al2023-ami-*-kernel-6.1-x86_64"]
  }
}

resource "aws_instance" "Ecommerce_Machine" {
  ami                         = data.aws_ami.latest_amz_linux.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.private_subnet.id
  vpc_security_group_ids      = [aws_security_group.backend_sg_private.id]
  associate_public_ip_address = false
  key_name                    = aws_key_pair.EcommerceEc2_ssh.key_name
  count                       = 1

  user_data = <<-EOF
              #!/bin/bash
              sudo yum update -y
              sudo curl -fsSL https://rpm.nodesource.com/setup_18.x | sudo bash -
              sudo yum install -y nodejs git

              cd /home/ec2-user
              sudo git clone https://github.com/StArLorDd88/3-tier_kubernetes_deployment.git app
              cd backend
              cd server
              sudo npm install
              sudo nohup node server.js > app.log 2>&1 &
              EOF

  tags = { Name = "Ecommerce_Backend_Private" }
}