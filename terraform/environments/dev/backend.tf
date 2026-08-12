# --- STATE FILE: Terraform's memory (Week 9, Tuesday, Slide 02) ---
# The .tfstate file maps the HCL code below to real resources in AWS.
# It must NOT live on a laptop: if the laptop dies, the mapping is gone.
# We store it centrally in S3, and use native S3 locking to LOCK it so two
# students running `terraform apply` at the same second can't corrupt it.
#
# This block is intentionally left as a template — plug in your own
# bucket/table names before running `terraform init` live in class.
terraform {
  backend "s3" {
    bucket         = "digitspots-week9-tfstate"
    key            = "week9-demo/dev/terraform.tfstate"
    region         = "us-east-1"
    use_lockfile   = true
    encrypt        = true
  }
}
