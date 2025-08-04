variable "general_configs" {
  description = "General configurations for the infrastructure"
  type = object({
    env    = optional(string, "dev")
    client = optional(string, "c1")
    region = optional(string, "us-east-2")
    index  = optional(string, "")
  })
}

variable "network_config" {
  description = "General configuration for the network"
  type = object({
    cidr                 = string
    private_subnets      = list(string),
    public_subnets       = optional(list(string), [""])
    enable_nat_gw        = optional(bool, true)
    single_nat_gw        = optional(bool, true)
    enable_dns_hostnames = optional(bool, true)
    public_subnet_tags   = optional(map(string), {})
    private_subnet_tags  = optional(map(string), {})
  })
}
