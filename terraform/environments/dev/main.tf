# --- MODULES: nobody writes one 5,000-line file (Week 9, Tuesday, Slide 03) ---
# Root module wires together a networking module and a compute module.
# Each module is independently reusable across environments (dev/staging/prod)
# by pointing a new environments/<env> folder at the same modules/ with
# different variable values.

module "networking" {
  source = "../../modules/networking"

  environment      = var.environment
  vpc_cidr         = var.vpc_cidr
  allowed_ssh_cidr = var.allowed_ssh_cidr
}

module "compute" {
  source = "../../modules/compute"

  environment    = var.environment
  vpc_id         = module.networking.vpc_id
  subnet_ids     = module.networking.public_subnet_ids
  security_group = module.networking.app_security_group_id
  instance_type  = var.instance_type
}
