terraform {

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.66.0"
    }
  }
  required_version = "1.17.3"
}

provider "aws" {

  default_tags {
    tags = {
      Environment = "Production"
      Project     = "Cloud Resume"
      CreatedBy   = "Ivan"
      ManagedBy   = "Terraform"
    }
  }

}
