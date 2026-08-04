output "aws_region" {
  description = "AWS region enforced for TF-05."
  value       = "us-east-1"
}

output "vpc_id" {
  description = "TF-05 VPC ID."
  value       = aws_vpc.main.id
}

output "security_group_id" {
  description = "Compound-risk security group ID."
  value       = aws_security_group.compound.id
}

output "ec2_instance_id" {
  description = "Compound-risk EC2 instance ID."
  value       = aws_instance.compound.id
}

output "ec2_public_ip" {
  description = "Public IPv4 address intentionally assigned for GT-004."
  value       = aws_instance.compound.public_ip
}

output "s3_bucket_name" {
  description = "Intentionally weak S3 bucket name."
  value       = aws_s3_bucket.data.bucket
}

output "iam_role_name" {
  description = "EC2 IAM role used by TF-05."
  value       = aws_iam_role.ec2_role.name
}

output "iam_policy_arn" {
  description = "Wildcard administrative IAM policy expected to fail the compliance Rego policy."
  value       = aws_iam_policy.administrative_shadow.arn
}

output "expected_custom_policy_result" {
  description = "Expected custom policy outcome for TF-05."
  value       = "2 policy groups pass: aws_security and tagging. 1 policy group fails: compliance/CUSTOM_IAM_001."
}
