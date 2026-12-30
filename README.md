# 🛡️ Enterprise Azure Kubernetes Service (AKS) • Zero-Trust Architecture

<div align="center">

[![Status](https://img.shields.io/badge/status-production--ready-brightgreen?style=for-the-badge&logo=git)]()
[![Domain](https://img.shields.io/badge/domain-Kubernetes--%26--Cloud--Security-blueviolet?style=for-the-badge)]()
[![Terraform](https://img.shields.io/badge/Terraform-1.6%2B-7B42BC?style=for-the-badge&logo=terraform)](https://www.terraform.io)
[![Azure AKS](https://img.shields.io/badge/Azure-AKS%20Private-0078D4?style=for-the-badge&logo=microsoft-azure)](https://azure.microsoft.com/en-us/products/kubernetes-service)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](LICENSE)
[![Security Hardened](https://img.shields.io/badge/security-NIST--800--207--ZeroTrust-red?style=for-the-badge&logo=shield)]()

**Engineered by [Tayyab Masood](https://github.com/tayyabmasood911)**  
*Cloud Solutions Architect & DevOps Platform Engineer*

</div>

---

## 📋 Executive Overview

**terraform-azure-aks-zero-trust** provisions a fully private, production-hardened Azure Kubernetes Service (AKS) cluster architected strictly around **NIST SP 800-207 Zero-Trust principles**. By combining **Azure CNI Overlay networking**, **Azure AD Workload Identity**, **Azure Key Vault Secrets Store CSI Driver**, **Azure Policy for Kubernetes (OPA Gatekeeper)**, and default-deny micro-segmentation, this platform eliminates implicit trust across every network vector and runtime identity.

### Key Architectural Tenets
- **Zero Public IP Exposure:** Fully private AKS control plane API server accessible exclusively through Azure Private DNS Zone and private endpoint peering.
- **Identity-Driven Access (No Static Credentials):** Pods obtain short-lived Azure AD tokens through Workload Identity Federation directly mapped to User-Assigned Managed Identities.
- **Kernel-Level Network Micro-Segmentation:** Azure Network Policy enforcement blocking all lateral East-West and unauthorized North-South traffic by default.
- **Hardware-Encrypted Secrets Store:** Secrets are stored in Azure Key Vault Premium with purge protection and mounted dynamically into pod memory via the CSI driver with auto-rotation.

---

## 🏛️ Architecture Blueprint

The diagram below details the private network perimeter, isolated node pools, Azure Key Vault integration, and policy guardrails:

![Architecture Blueprint](docs/architecture.svg)

---

## 🚀 Key Features

| Capability | Specification | Architectural Value |
| :--- | :--- | :--- |
| **Private Control Plane** | Private AKS cluster with Azure Private DNS | Protects API server from external Internet scans and DDoS attempts |
| **Azure CNI Overlay** | Pod CIDR `192.168.0.0/16` with overlay routing | Prevents VNet IP exhaustion while preserving native Azure VNet speed |
| **Dedicated Node Taints** | System Pool: `CriticalAddonsOnly=true:NoSchedule` | Prevents user workloads from starving Kubernetes core control services |
| **Secrets Store CSI Driver** | In-memory `tmpfs` mounts with 2m auto-rotation | Eliminates static Kubernetes Secret objects stored in etcd |
| **Azure Policy (Gatekeeper)** | Built-in admission controller guardrails | Enforces non-root containers, drop all capabilities, and CPU/RAM requests |
| **Workload Identity** | OIDC token exchange via Azure Active Directory | Eliminates service principal credentials and connection strings in code |

---

## 📂 Repository Structure

```tree
terraform-azure-aks-zero-trust/
├── .github/
│   └── workflows/
│       └── ci.yml                 # Automated Terraform validation pipeline
├── config/
│   └── production.env.example     # Environment variable reference
├── docs/
│   └── architecture.svg           # High-clarity vector architecture visual (White theme)
├── tests/
│   └── test_validation.py         # Automated pytest test validation suite
├── .gitattributes                 # Linguist overrides and line ending standardization
├── .gitignore                     # Ignore state, tfvars, and local caches
├── backend.tf.example             # Remote Azure Storage state backend template
├── LICENSE                        # MIT License
├── Makefile                       # Lifecycle automation commands
├── aks.tf                         # Private AKS cluster, OIDC, CNI Overlay, and Addons
├── keyvault_secrets_provider.tf   # Azure Key Vault, Private Endpoints, and CSI RBAC
├── main.tf                        # VNet, Subnets, Private DNS, and Managed Identity
├── network_policies.tf            # Declarative Zero-Trust Kubernetes network policies
├── node_pools.tf                  # Autoscaling user workload node pool
├── outputs.tf                     # Exported cluster IDs, OIDC issuer, and Key Vault URIs
├── providers.tf                   # AzureRM and AzureAD provider settings
├── terraform.tfvars.example       # Production variable template
├── variables.tf                   # Strongly validated variable declarations
├── versions.tf                    # Terraform and Azure provider version locks
└── README.md                      # Comprehensive production documentation
```

---

## ⚡ Quick Start Guide

### Prerequisites
- [Terraform CLI](https://developer.hashicorp.com/terraform/downloads) (`>= 1.6.0`)
- Azure CLI authenticated with Contributor and User Access Administrator permissions:
  ```bash
  az login
  az account show
  ```

### Step 1: Clone Repository
```bash
git clone https://github.com/tayyabmasood911/terraform-azure-aks-zero-trust.git
cd terraform-azure-aks-zero-trust
```

### Step 2: Configure Remote State & Environment Variables
```bash
cp backend.tf.example backend.tf
# Replace placeholder Azure Storage values in backend.tf

cp terraform.tfvars.example terraform.tfvars
# Adjust location, cluster_name, and node pool sizes as desired
```

> **Private Cluster Note:** `network_policies.tf` applies `default-deny-all` and `allow-dns-egress` via `kubernetes_network_policy_v1` directly to the cluster. Because `private_cluster_enabled = true`, run `terraform apply` from a runner/bastion inside the peered VNet (or apply equivalent manifests via `az aks command invoke` or Flux/Argo CD).

### Step 3: Initialize Terraform
```bash
terraform init
```

### Step 4: Validate & Plan Execution
```bash
terraform validate
terraform plan -out=tfplan.binary
```

### Step 5: Provision Infrastructure
```bash
terraform apply tfplan.binary
```

---

## ⚙️ Configuration Reference

### Input Variables (`variables.tf`)

| Variable | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `resource_group_name` | `string` | `"rg-aks-zerotrust-prod"` | Name of resource group |
| `location` | `string` | `"eastus2"` | Azure datacenter region |
| `cluster_name` | `string` | `"aks-zerotrust-production"` | AKS cluster identifier |
| `vnet_cidr` | `string` | `"10.240.0.0/16"` | Virtual Network address space |
| `aks_subnet_cidr` | `string` | `"10.240.0.0/20"` | Subnet allocated for AKS nodes |
| `kubernetes_version` | `string` | `"1.29.2"` | Kubernetes control plane version |
| `system_node_count` | `number` | `3` | System node pool baseline capacity |
| `user_node_min_count` | `number` | `3` | Workload pool autoscaling minimum |
| `user_node_max_count` | `number` | `10` | Workload pool autoscaling maximum |

---

## 🧪 Verification & Automated Testing

Run the automated integrity test suite:

```bash
# Run tests via Makefile
make test

# Or run pytest directly
pytest tests/test_validation.py -v
```

For Terraform formatting and validation:
```bash
make fmt
make validate
```

---

## 🔒 Security & Compliance Standards

1. **NIST SP 800-207 Zero Trust:** All internal cluster network communication requires explicit authorization; untrusted namespaces cannot query other pods or external endpoints.
2. **Ephemeral OS Disks:** Nodes execute entirely on host cache storage, ensuring zero state persists across node reboots or scale-in events.
3. **Hardware Purge Protection:** Key Vault soft-delete and purge protection prevent malicious or accidental credential deletion.
4. **Vulnerability Reporting:** Review [SECURITY.md](SECURITY.md) for responsible disclosure procedures.

---

## 👤 Author & Maintainer

**Tayyab Masood**
- GitHub: [@tayyabmasood911](https://github.com/tayyabmasood911)
- LinkedIn: [Tayyab Masood](https://www.linkedin.com/in/tayyabmasood911)
- Portfolio Showcase: [cloud-devops-portfolio](https://github.com/tayyabmasood911/cloud-devops-portfolio)

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
