# CAP01 ShopNest – AWS + Azure Terraform project

This repository follows the requested `cap01-shopnest/` layout. It is a Terraform
starter for the Learnlytica Retail Customer Portal capstone.

## Important

- The `app/` directory is a placeholder for the trainer-provided ShopNest source.
  This ZIP does not invent or replace the supplied application.
- The Terraform uses `container_image` as an input. Set it to the exact image you
  already pushed, ideally an immutable digest. Do not rebuild or push another image
  unless you intentionally change the application.
- The previously discussed Docker Hub image names were for other practice projects,
  not confirmed ShopNest. Therefore the image URI is deliberately a required input.
- The AWS ALB listener in this starter is HTTP/80 for initial connectivity testing.
  The assessment requires HTTPS/443 from your allow-list. Add an ACM certificate
  and HTTPS listener before calling it assessment-ready.
- Azure NSG allows application port 8080 only from your allow-listed CIDR and SSH
  only from your admin CIDR. The Azure VM uses Docker to run the configured image.
- Secrets are not included. Store the real signing key in S3 SSE-KMS and Azure Key
  Vault using workload identities; never put key material in Git, tfvars or image.
- Review `terraform plan` and your sandbox budget before every apply. NAT Gateway,
  ALB, ECS, VM, Key Vault and other resources can incur charges.

## Layout

```text
cap01-shopnest/
├── app/                         # Put trainer-provided ShopNest app here
├── README.md
├── requirements.txt
├── scripts/
├── tools/
└── infra/
    ├── aws/
    │   ├── versions.tf
    │   ├── provider.tf
    │   ├── variables.tf
    │   ├── network.tf
    │   ├── security.tf
    │   ├── ecr.tf
    │   ├── ecs.tf
    │   ├── alb.tf
    │   ├── iam.tf
    │   ├── storage.tf
    │   ├── monitoring.tf
    │   └── outputs.tf
    └── azure/
        ├── versions.tf
        ├── provider.tf
        ├── variables.tf
        ├── main.tf
        ├── network.tf
        ├── security.tf
        ├── vm.tf
        ├── acr.tf
        ├── keyvault.tf
        ├── monitoring.tf
        └── outputs.tf
```

## 1. Set the image you already pushed

Use the exact repository and tag/digest from your Docker registry. For example:

```bash
export SHOPNEST_IMAGE='YOUR_REGISTRY/ YOUR_REPOSITORY:YOUR_TAG'
```

Remove the space in the example and replace it with your actual image URI. For a
registry digest, use `registry/repository@sha256:...`.

## 2. AWS

Prerequisites: AWS CLI authenticated to your approved sandbox and Terraform installed.

```bash
aws sts get-caller-identity
cd infra/aws
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and enter approved region, allow-list IP, learner ID,
expiry, and the existing image URI.

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Confirm the ECS service and target health:

```bash
aws ecs describe-services --cluster cap01-shopnest --services cap01-shopnest-service
aws elbv2 describe-target-groups --names cap01-shopnest-tg
```

Test the temporary HTTP endpoint:

```bash
curl -i http://$(terraform output -raw alb_dns_name)/health
```

The task definition expects the app to listen on port 8080 and provide `/health`.
If your trainer README assigns a different port, change `app_port` in tfvars and
the corresponding app configuration.

## 3. Azure

Prerequisites: Azure CLI authenticated to the approved subscription and Terraform installed.

```bash
az login
az account show
cd ../azure
cp terraform.tfvars.example terraform.tfvars
```

Edit all values. ACR and Key Vault names must be globally unique. `container_image`
must be an image accessible to the VM. For a private registry, configure managed
identity pull permissions and registry login before running the container.

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Get the VM public IP:

```bash
terraform output -raw vm_public_ip
```

The VM cloud-init installs Docker. Use Azure Run Command to pull and run your image
after the VM is ready and registry authentication has been configured.

## 4. Do not forget the capstone work

This starter does not yet implement all acceptance gates. Complete and test:
- AWS HTTPS/ACM listener and Azure HTTPS edge/WAF.
- S3 signing key upload with SSE-KMS and correct least-privilege runtime retrieval.
- Azure Key Vault secret creation and VM managed-identity retrieval.
- AWS CloudWatch metric filter/alarm/SNS and Azure Log Analytics alerts.
- CI/CD with GitHub OIDC, image scan, approval, same digest promotion and rollback.
- `smoke.sh`, `idor-test.sh`, negative tests, failure drills and evidence manifest.
- Remote state and locking per your trainer's sandbox instructions.

## Destroy

Destroy only resources belonging to your own capstone:

```bash
# From infra/aws
terraform destroy

# From infra/azure
terraform destroy
```
