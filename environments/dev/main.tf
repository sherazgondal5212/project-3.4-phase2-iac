module "network" {
  source   = "../../modules/network"
  name     = "gda-p34"
  vpc_cidr = "10.0.0.0/16"
}

module "app" {
  source     = "../../modules/app"
  name       = "gda-p34"
  vpc_id     = module.network.vpc_id
  subnet_ids = module.network.public_subnet_ids
}

output "alb_url" { value = "http://${module.app.alb_dns}" }
