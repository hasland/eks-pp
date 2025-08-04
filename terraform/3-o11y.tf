data "aws_eks_cluster_auth" "main" {
  name = module.eks.cluster_name
}

resource "random_password" "grafana_password" {
  length           = 16
  special          = true
  override_special = "!#@_-<>"
}

resource "helm_release" "kube-prometheus-stack" {
  name             = "o11y"
  namespace        = "monitoring"
  repository       = "https://prometheus-community.github.io/helm-charts"
  version          = "75.15.1"
  chart            = "kube-prometheus-stack"
  create_namespace = true
  values = [<<EOF
    crds:
      upgradeJob:
        enabled: true
    alertmanager:
      alertmanagerSpec:
        storage:
          volumeClaimTemplate:
            spec:
              storageClassName: "gp3"
              resources:
                requests:
                  storage: "10Gi"
    grafana:
      adminUser: "admin"
      adminPassword: "${random_password.grafana_password.result}"
    prometheus:
      prometheusSpec:
        retention: "5d"
        retentionSize: "18GB"
        persistentVolumeClaimRetentionPolicy:
          whenDeleted: Delete
          whenScaled: Delete
        storageSpec:
          volumeClaimTemplate:
            spec:
              storageClassName: "gp3"
              resources:
                requests:
                  storage: "20Gi"
  EOF
  ]

  depends_on = [
    module.eks,
    kubernetes_storage_class_v1.gp3,
  ]
}