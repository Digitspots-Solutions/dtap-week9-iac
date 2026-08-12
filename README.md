# Week 9 Demo: Infrastructure as Code & CI/CD

Companion codebase for the Digitspots Cloud Accelerator (Cohort 1) Week 9
instructor playbook — Tuesday (Terraform) and Thursday (CI/CD Pipelines).
Built to be shown on screen, not deployed as-is: bucket/role names are
placeholders, and the deploy steps in `ci-cd.yml` are `echo` stand-ins for
real AWS CLI calls so nothing fires accidentally mid-lecture.

## Layout

```
app/                          Tiny Express + TypeScript app (the thing being deployed)
terraform/
  environments/dev/           Root module — what students actually `apply`
  modules/networking/         VPC, subnets, IGW, the drift-demo security group
  modules/compute/            ALB + Blue/Green target groups, ASGs, launch templates
.github/workflows/
  terraform.yml               Tuesday: plan on PR, apply on merge to main
  ci-cd.yml                   Thursday: build -> test -> deploy Green -> flip traffic
docs/
  drift-demo-script.md        Step-by-step for the "open port 22" drift demo
  branch-protection.md        Step-by-step for the branch-protection demo
```

## Tuesday: Infrastructure as Code

- **Declarative vs. imperative**: `terraform/modules/*` describes end state,
  not API call order.
- **Providers**: `terraform/environments/dev/providers.tf`.
- **State file**: `terraform/environments/dev/backend.tf` — S3 backend +
  DynamoDB lock table, with comments explaining why state can't live on a
  laptop.
- **Modules**: `networking` and `compute` are separate, reusable modules
  wired together in `environments/dev/main.tf`.
- **Drift detection**: walk through `docs/drift-demo-script.md` live —
  the security group in `modules/networking/main.tf` is built for this.

## Thursday: CI/CD Pipelines

- **CI vs. CD**: `.github/workflows/ci-cd.yml` — `build-and-test` is CI,
  `deploy-green` behind a `environment: production` approval gate is CD
  (Delivery), and `switch-traffic` is the automated last mile.
- **Blue/Green**: `terraform/modules/compute/main.tf` provisions two
  target groups (`blue`, `green`) behind one ALB listener. The
  `switch-traffic` job in the workflow is the "flip the switch" moment —
  the rollback command is right there in the same step.
- **Secrets, not hardcoded keys**: both workflows use
  `aws-actions/configure-aws-credentials` with `role-to-assume` (OIDC) —
  no AWS access keys stored anywhere in this repo. Good prompt for the
  "bots scan public repos" warning.
- **Branch protection**: `docs/branch-protection.md` for the live demo.

## Running the app locally (optional, to show a real build/test cycle)

```bash
cd app
npm install
npm test
npm run build
npm start   # http://localhost:3000/health
```

## Using the Terraform (only if you have a throwaway AWS sandbox account)

1. Create the S3 bucket + DynamoDB table referenced in
   `terraform/environments/dev/backend.tf`, or swap in your own names.
2. `cd terraform/environments/dev && terraform init && terraform plan`
3. Never run `terraform apply` against a shared/production account live
   in class without a plan review first — same rule you're teaching.
