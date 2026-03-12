output "instance_id" {
  description = "EC2 instance ID"
  value       = module.ec2_instance.id
}

output "public_ip" {
  description = "EC2 public IP address"
  value       = module.ec2_instance.public_ip
}

output "public_dns" {
  description = "EC2 public DNS"
  value       = module.ec2_instance.public_dns
}

output "security_group_id" {
  description = "EC2 security group ID"
  value       = aws_security_group.ec2.id
}
