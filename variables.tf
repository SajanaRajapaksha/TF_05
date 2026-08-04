variable "name_prefix" {
  description = "Prefix used for TF-05 resource names."
  type        = string
  default     = "tf05-compound-risk"

  validation {
    condition     = length(var.name_prefix) >= 3 && length(var.name_prefix) <= 32
    error_message = "name_prefix must be between 3 and 32 characters."
  }
}

variable "instance_type" {
  description = "Small EC2 instance used for the controlled compound-risk experiment."
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t3.micro", "t2.micro"], var.instance_type)
    error_message = "Use t3.micro or t2.micro for the controlled low-cost experiment."
  }
}

variable "environment" {
  description = "Environment tag value used by the custom tagging policy."
  type        = string
  default     = "research"
}

variable "owner" {
  description = "Owner tag value used by the custom tagging policy."
  type        = string
  default     = "MScResearch"
}
