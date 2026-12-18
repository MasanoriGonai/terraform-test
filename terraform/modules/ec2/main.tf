resource "aws_instance" "ec2-instance" {
  ami                    = "ami-08ce76bae392de7dc" # AMIのIDを指定 - AWS Linux 2023
  instance_type          = "t2.micro" # インスタンスタイプの指定
  subnet_id              = var.subnet_id
  key_name               = var.key_pair_name
  vpc_security_group_ids = [var.security_group_id]
 
  root_block_device {
    volume_size = 20
    volume_type = "gp3"
    encrypted   = true
  }
 
  tags = {
    Name = "EC2_terraform_test"
  }
}
 
# Final output
output "PublicIP" {
  value = aws_instance.ec2-instance.public_ip
}

# nginx setup
resource "null_resource" "setup-nginx" {
 
  # ssh into the ec2 instance
  connection {
    type        = "ssh"
    user        = "ec2-user"
    private_key = var.private_key_pem
    host        = aws_instance.ec2-instance.public_ip
  }
 
  provisioner "remote-exec" {
    inline = [
      "sudo dnf update -y",
      "sudo dnf install docker -y",
      "sudo systemctl start docker",
      "sudo docker run -d -p 80:80 nginx:latest",
    ]
  }
 
  # wait for ec2 to be created
  depends_on = [aws_instance.ec2-instance]
 
}