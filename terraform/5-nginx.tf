resource "helm_release" "nginx" {
  name             = "ingress-nginx"
  namespace        = "ingress-nginx"
  repository       = "https://kubernetes.github.io/ingress-nginx"
  chart            = "ingress-nginx"
  create_namespace = true
  version          = "4.13.0"
  values = [<<EOF
  controller:
    progressDeadlineSeconds: 30
    service:
      annotations:
        service.beta.kubernetes.io/aws-load-balancer-scheme: external
        service.beta.kubernetes.io/aws-load-balancer-nlb-target-type: instance
        service.beta.kubernetes.io/aws-load-balancer-type: nlb
  EOF
  ]

  depends_on = [
    module.eks,
    kubernetes_storage_class_v1.gp3,
  ]
}

data "kubernetes_service_v1" "lb_external_ip" {
  metadata {
    name      = "ingress-nginx-controller"
    namespace = "ingress-nginx"
  }
  depends_on = [ helm_release.nginx ]
}