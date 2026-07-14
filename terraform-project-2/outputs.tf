output "mgmt_public_ip" {
  value = module.ec2_mgmt.public_ip
}


output "cluster_name" {
  value = module.eks_service.cluster_name
}

output "cluster_endpoint" {
  value = module.eks_service.cluster_endpoint
}