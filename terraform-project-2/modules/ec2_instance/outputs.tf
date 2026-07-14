

# Gives the EC2 instance IDs
output "instance_id" {
  value = aws_instance.general.id
}

# Gives the public IPs (PIP) for the instances
output "public_ip" {
  value = aws_instance.general.public_ip
}

# Gives the private IPs for the instances
output "private_ip" {
  value = aws_instance.general.private_ip
}


output "mgmt_role_arn" {
  value = aws_iam_role.mgmt_box_role.arn
}