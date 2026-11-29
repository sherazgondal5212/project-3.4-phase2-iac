terraform {
  required_version = ">= 1.10.0"

  backend "s3" {
    bucket       = "gda-tfstate-734702670621-us-east-1"
    key          = "project-3.4/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      Project   = "project-3.4-phase2-iac"
      ManagedBy = "terraform"
      Owner     = "gondal-digital-agency"
    }
  }
}
