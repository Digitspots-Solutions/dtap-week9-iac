# Live Demo Script: Drift Detection (Tuesday, Slide 03)

Scenario for class: "If a junior dev accidentally opens port 22 to the
world in the AWS console, what happens?"

1. `cd terraform/environments/dev && terraform init && terraform apply`
   — SSH is restricted to `var.allowed_ssh_cidr` (see `terraform/modules/networking/main.tf`).
2. In the AWS Console, open the `week9-dev-app-sg` security group and
   edit the port 22 inbound rule to `0.0.0.0/0`.
3. Back in the terminal: `terraform plan`.
   - Terraform shows a diff: the SG rule in AWS no longer matches the
     code. This is drift.
4. `terraform apply` — Terraform reverts the SG rule back to the
   restricted CIDR, because the code is the source of truth.

Emphasize: Terraform doesn't silently accept whatever's in the console.
The code wins, every time you run `apply`.
