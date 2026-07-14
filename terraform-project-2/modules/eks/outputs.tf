

# Gives the EKS Cluster Name
output "cluster_name" {
  value = aws_eks_cluster.eks_cluster.name
}


# Gives the EKS Cluster Endpoint
output "cluster_endpoint" {
  value = aws_eks_cluster.eks_cluster.endpoint
}