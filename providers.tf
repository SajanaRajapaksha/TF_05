# TF-05 is intentionally restricted to the us-east-1 AWS region.
provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      Project     = "MSc-IaC-Security-Evaluation"
      Scenario    = "TF-05"
      ManagedBy   = "Terraform"
      Purpose     = "ControlledSecurityResearch"
      Environment = "research"
      Owner       = "MScResearch"
    }
  }
}
