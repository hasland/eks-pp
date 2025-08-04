resource "kubernetes_storage_class_v1" "gp3" {
  metadata {
    name = "gp3"
  }
  storage_provisioner    = "ebs.csi.aws.com"
  reclaim_policy         = "Delete"
  volume_binding_mode    = "WaitForFirstConsumer"
  allow_volume_expansion = true
  parameters = {
    type   = "gp3"
    fsType = "ext4"
  }

  depends_on = [module.eks, module.irsa-ebs-csi]
}

resource "kubernetes_namespace_v1" "app" {
  metadata {
    annotations = {
      used-for = "app"
    }

    labels = {
      used-for = "app"
    }

    name = "app"
  }

  depends_on = [module.eks, module.irsa-ebs-csi]
}

resource "kubernetes_deployment_v1" "app" {
  metadata {
    name = "poc-app-python"
    labels = {
      app = "poc-app-python"
    }
    namespace = kubernetes_namespace_v1.app.metadata[0].name
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = "poc-app-python"
      }
    }

    template {
      metadata {
        labels = {
          app = "poc-app-python"
        }
      }

      spec {
        container {
          image = "hasland/sample-py-prom:0.1.0"
          name  = "python-app"

          resources {
            limits = {
              cpu    = "1"
              memory = "1024Mi"
            }
            requests = {
              cpu    = "250m"
              memory = "50Mi"
            }
          }

          liveness_probe {
            http_get {
              path = "/"
              port = 5000

            }

            initial_delay_seconds = 15
            period_seconds        = 3
            failure_threshold     = 5
            timeout_seconds       = 3
          }

          readiness_probe {
            http_get {
              path = "/"
              port = 5000

            }

            initial_delay_seconds = 5
            period_seconds        = 3
            failure_threshold     = 5
            timeout_seconds       = 3
          }
        }
      }
    }
  }

  depends_on = [ module.eks, kubernetes_namespace_v1.app ]
}

resource "kubernetes_service_v1" "app" {
  metadata {
    name      = "poc-app-python"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
    labels = {
      app = kubernetes_deployment_v1.app.metadata[0].labels.app
    }
  }
  spec {
    selector = {
      app = kubernetes_deployment_v1.app.metadata[0].labels.app
    }
    session_affinity = "ClientIP"
    port {
      name        = "http"
      protocol    = "TCP"
      port        = 80
      target_port = 5000
    }

    type = "ClusterIP"
  }

  depends_on = [ module.eks, kubernetes_namespace_v1.app, kubernetes_deployment_v1.app ]
}

resource "kubernetes_ingress_v1" "app" {
  metadata {
    name = "poc-app-python"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
    annotations = {
      "nginx.ingress.kubernetes.io/use-regex" = "true"
      "nginx.ingress.kubernetes.io/rewrite-target" = "/$2"
    }
  }

  spec {
    ingress_class_name = "nginx"
    rule {
      http {
        path {
          backend {
            service {
              name = kubernetes_service_v1.app.metadata[0].name
              port {
                number = 80
              }
            }
          }

          path = "/app(/|$)(.*)"
          path_type = "ImplementationSpecific"
        }
      }
    }
  }
  depends_on = [ kubernetes_service_v1.app, kubernetes_namespace_v1.app, kubernetes_deployment_v1.app, helm_release.nginx ]
}

# TODO: error while applying all-in-one due to -> https://github.com/hashicorp/terraform-provider-kubernetes/issues/2673 
# resource "kubernetes_manifest" "app_service_monitor" {
#   manifest = {
#     "apiVersion" = "monitoring.coreos.com/v1"
#     "kind"       = "ServiceMonitor"
#     "metadata" = {
#       "name"      = "poc-app-python"
#       "namespace" = kubernetes_deployment_v1.app.metadata[0].namespace
#       "labels" = {
#         "release" = "o11y"
#       }
#     } 
#     "spec" = {
#       "endpoints" = [
#         {
#           "port"     = "http"
#           "interval" = "15s"
#           "path"     = "/metrics"
#         }
#       ]
#       "namespaceSelector" = {
#         "matchNames" = [kubernetes_deployment_v1.app.metadata[0].namespace]
#       }
#       "selector" = {
#         "matchLabels" = {
#           "app" = kubernetes_deployment_v1.app.metadata[0].labels.app
#         }
#       }
#     }
#   }
#   depends_on = [ helm_release.kube-prometheus-stack ]
# }