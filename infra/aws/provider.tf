provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Project  = "RetailCustomerPortal"
      Owner    = var.owner
      Capstone = "CAP01"
      Env      = var.environment
      Expiry   = var.expiry
    }
  }
}
data "aws_availability_zones" "available" {
  state = "available"
}
data "aws_caller_identity" "current" {}
