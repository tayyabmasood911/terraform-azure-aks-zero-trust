# ==============================================================================
# Zero-Trust Baseline Kubernetes Network Policies
# Default Deny All Ingress & Egress across Workload Namespaces
# ==============================================================================

locals {
  default_deny_network_policy = <<-YAML
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
  namespace: default
spec:
  podSelector: {}
  policyTypes:
  - Ingress
  - Egress
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-dns-egress
  namespace: default
spec:
  podSelector: {}
  policyTypes:
  - Egress
  egress:
  - to:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: kube-system
    ports:
    - protocol: UDP
      port: 53
    - protocol: TCP
      port: 53
YAML
}

resource "local_file" "network_policy_manifest" {
  content  = local.default_deny_network_policy
  filename = "${path.module}/config/zero_trust_network_policy.yaml"
}
