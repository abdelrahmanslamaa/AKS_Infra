# 🏗️ Azure Kubernetes Infrastructure (IaC) 

This repository contains the **Infrastructure as Code (IaC)** used to provision a production-ready environment on Microsoft Azure. The entire stack is modularized using **Terraform** for high reusability and maintainability.

---

## 🛰️ Infrastructure Components

| Component | Service | Description |
| :--- | :--- | :--- |
| **Compute** | **AKS** | Managed Kubernetes cluster for hosting the Laravel application. |
| **Registry** | **ACR** | Private Docker registry for secure image storage and versioning. |
| **Security** | **Key Vault** | Secure storage for Service Principals, SSH private keys, and app secrets. |
| **Network** | **VNet** | Custom Virtual Network with dedicated subnets for AKS nodes and pods. |
| **Automation** | **Jenkins** | Dedicated infrastructure to handle CI/CD automated builds and deployments. |

---

## 🛠️ Modular Architecture

The project is organized into **Terraform Modules** to ensure a DRY (Don't Repeat Yourself) workflow and clean separation of concerns:

* **`./modules/vnet`**: Defines the network backbone, including Subnets, Route Tables, and Network Security Groups (NSGs).
* **`./modules/aks`**: Provisions the Kubernetes control plane, managed node pools, and RBAC configurations.
* **`./modules/acr`**: Sets up the container registry with automated pull permissions for the AKS cluster.
* **`./modules/keyvault`**: Manages sensitive data, including SSH keys for node access and Service Principal secrets.
* **`./jenkins_infra`**: Jenkins pipeline for creating infrastructure.
---

## 🔐 Security & Access Control

-   **Secrets Management:** No secrets are stored in plain text. All sensitive variables are injected via **Azure Key Vault**.
-   **SSH Security:** SSH access to worker nodes is disabled by default. When needed, the private key is retrieved securely from the Key Vault.
-   **Network Isolation:** The AKS cluster is integrated into a private VNet. Subnet delegation is used to manage IP allocation for pods efficiently.
-   **Identity & Access:** Uses **Azure AD (Entra ID)** integration and Managed Identities for secure communication between Azure services.

---

## 🚀 Deployment Guide

### Prerequisites
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) installed and authenticated (`az login`).
- [Terraform CLI](https://developer.hashicorp.com/terraform/downloads) (v1.5+).
- An active Azure Subscription.

## 🚀 Execution Steps

### 1. Initialize Terraform

```bash
terraform init
```

### 2. Review Infrastructure Plan

```bash
terraform plan -out=main.tfplan
```

### 3. Provision Resources

```bash
terraform apply "main.tfplan"
```

---

## 🔄 Lifecycle & Cleanup

This infrastructure is **ephemeral** and fully integrated with the `destroy_CI` Jenkins pipeline.

### Pipeline Workflow

1. **Kubernetes Drain**
   The pipeline first deletes Kubernetes `LoadBalancer` services to release the associated **Public IP addresses**.

2. **Infrastructure Teardown**
   Terraform executes a `destroy` command to remove all managed resources in the correct **dependency order**.

---

## 👨‍💻 Maintained By

**Abdelrahman — DevOps Engineer**
