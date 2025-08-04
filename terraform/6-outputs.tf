output "cluster_name" {
  value = module.eks.cluster_name
}

output "cluster_region" {
  value = var.general_configs.region
}

output "grafana_creds" {
  value = {
    username = "admin"
    password = random_password.grafana_password.result
  }
  sensitive = true
}

output "lb_external_ip" {
  value = data.kubernetes_service_v1.lb_external_ip.status[0].load_balancer[0].ingress[0].hostname
}