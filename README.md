# Production-ready Terraform EKS (Modules) - Bundle

**What's included**
- `modules/vpc` : VPC using terraform-aws-modules/vpc/aws
- `modules/iam` : Cluster & NodeGroup IAM roles (production ready)
- `modules/eks` : EKS module (terraform-aws-modules/eks/aws) configured to use provided IAM roles and enable IRSA
- `scripts/` : Helper scripts to bootstrap backend, create OIDC provider & IRSA roles, and install addons
- `main.tf`, `variables.tf`, `outputs.tf` : Root module wiring everything together
- S3 backend configured in `main.tf` (you must bootstrap the S3 bucket & DynamoDB table before `terraform init`)

**Design choices**
- IAM roles are explicitly created (best practice for production)
- IRSA is supported; scripts help create service-account-specific roles
- Addons installation is automated via scripts (aws cli) but can be converted into Terraform resources if preferred
- Backend (S3 + DynamoDB) bootstrap is done via `scripts/bootstrap-backend.sh`

---

## Quick Steps (high level)

1. Create backend S3 bucket and DynamoDB table (see `scripts/bootstrap-backend.sh`)
2. Configure AWS CLI credentials for the IAM user that will run Terraform
3. Run `terraform init`
4. Run `terraform plan`
5. Run `terraform apply -auto-approve`
6. After cluster is ready run `scripts/create-oidc-and-irsa.sh` to create OIDC provider and IRSA roles for EBS CSI and ALB Controller
7. Run `scripts/install-addons.sh` to install EKS addons (vpc-cni, coredns, kube-proxy) and deploy EBS CSI & ALB Controller

---

## Important notes

- Replace bucket names, AWS account ID and region variables if needed.
- `scripts/bootstrap-backend.sh` will create S3 bucket and DynamoDB table in your account (requires proper IAM permissions).
- The `terraform-aws-modules/eks/aws` module version is pinned; update versions when required.

