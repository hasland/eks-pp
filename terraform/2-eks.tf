data "aws_availability_zones" "available" {
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.0.1"

  name = "${local.name_prefix}-eks-vpc${local.name_suffix}"
  cidr = var.network_config.cidr

  azs             = slice(data.aws_availability_zones.available.names, 0, 3)
  private_subnets = var.network_config.private_subnets
  public_subnets  = var.network_config.public_subnets

  enable_nat_gateway   = var.network_config.enable_nat_gw
  single_nat_gateway   = var.network_config.single_nat_gw
  enable_dns_hostnames = var.network_config.enable_dns_hostnames
  private_subnet_tags  = var.network_config.private_subnet_tags
  public_subnet_tags   = var.network_config.public_subnet_tags
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.0.7"

  name               = "${local.name_prefix}-eks${local.name_suffix}"
  kubernetes_version = "1.32"

  endpoint_public_access                   = true
  enable_cluster_creator_admin_permissions = true

  addons = {
    aws-ebs-csi-driver = {
      service_account_role_arn = module.irsa-ebs-csi.iam_role_arn
    },
    coredns = {}
    eks-pod-identity-agent = {
      before_compute = true
    }
    kube-proxy = {}
    vpc-cni = {
      before_compute = true
    }
  }

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  eks_managed_node_groups = {
    one = {
      name     = "node-group-1"
      ami_type = "AL2023_x86_64_STANDARD"

      instance_types = ["t3.small"]

      min_size     = 1
      max_size     = 5
      desired_size = 3
    }
  }

}

# https://aws.amazon.com/blogs/containers/amazon-ebs-csi-driver-is-now-generally-available-in-amazon-eks-add-ons/ 
data "aws_iam_policy" "ebs_csi_policy" {
  arn = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
}

module "irsa-ebs-csi" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-assumable-role-with-oidc"
  version = "5.59.0"

  create_role                   = true
  role_name                     = "AmazonEKSTFEBSCSIRole-${module.eks.cluster_name}"
  provider_url                  = module.eks.oidc_provider
  role_policy_arns              = [data.aws_iam_policy.ebs_csi_policy.arn]
  oidc_fully_qualified_subjects = ["system:serviceaccount:kube-system:ebs-csi-controller-sa"]
}
