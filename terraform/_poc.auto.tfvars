general_configs = {
  "env"    = "poc"
  "client" = "pp"
}

network_config = {
  cidr                 = "10.100.0.0/16"
  private_subnets      = ["10.100.1.0/24", "10.100.2.0/24", "10.100.3.0/24"]
  public_subnets       = ["10.100.50.0/24", "10.100.51.0/24", "10.100.52.0/24"]
  enable_nat_gw        = true
  single_nat_gw        = true
  enable_dns_hostnames = true
  private_subnet_tags = {
    "kubernetes.io/role/elb" = 1
  }
  public_subnet_tags = {
    "kubernetes.io/role/elb" = 1
  }
}