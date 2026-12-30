# ==============================================================================
# Zero-Trust Baseline Kubernetes Network Policies
# Default Deny All Ingress & Egress across the default namespace, plus DNS egress.
#
# IMPORTANT (Private Cluster):
# Because `private_cluster_enabled = true`, applying these `kubernetes_network_policy_v1`
# resources requires running Terraform from a VNet-connected runner or bastion host.
# If running from outside the VNet, disable/target these resources and apply an
# equivalent manifest via `az aks command invoke` or Flux/Argo CD GitOps.
# ==============================================================================

resource "kubernetes_network_policy_v1" "default_deny_all" {
  metadata {
    name      = "default-deny-all"
    namespace = "default"
  }

  spec {
    pod_selector {}
    policy_types = ["Ingress", "Egress"]
  }

  depends_on = [azurerm_kubernetes_cluster.aks]
}

resource "kubernetes_network_policy_v1" "allow_dns_egress" {
  metadata {
    name      = "allow-dns-egress"
    namespace = "default"
  }

  spec {
    pod_selector {}
    policy_types = ["Egress"]

    egress {
      to {
        namespace_selector {
          match_labels = {
            "kubernetes.io/metadata.name" = "kube-system"
          }
        }
      }

      ports {
        protocol = "UDP"
        port     = 53
      }

      ports {
        protocol = "TCP"
        port     = 53
      }
    }
  }

  depends_on = [azurerm_kubernetes_cluster.aks]
}
