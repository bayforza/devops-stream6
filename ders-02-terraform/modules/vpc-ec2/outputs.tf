output "vpc_id" {
  value = aws_vpc.this.id
}

output "public_ip" {
  value = aws_instance.web.public_ip
}

output "ssh_command" {
  value = "ssh ec2-user@${aws_instance.web.public_ip}"
}
