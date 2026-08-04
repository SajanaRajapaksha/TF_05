# TF-05 - Critical Edge-Case Repository

TF-05 is a deliberately worse Terraform repository for the MSc IaC Security
Framework. It now uses exactly **8 Terraform AWS resources** so the same number
of findings has stronger per-resource impact in the score model.

The scenario is intentionally risky but still Terraform-plan/AWS-apply viable.
The critical misconfigs are ordinary cloud anti-patterns, not invalid Terraform
or AWS combinations.

## Resource Count

TF-05 contains exactly **8 managed AWS resources**:

1. `aws_vpc.main` - experiment VPC.
2. `aws_subnet.public` - public subnet with `map_public_ip_on_launch = true`.
3. `aws_internet_gateway.main` - Internet gateway.
4. `aws_default_route_table.public` - default route table with `0.0.0.0/0` to the Internet gateway.
5. `aws_security_group.compound` - all TCP ports open to the Internet and unrestricted egress.
6. `aws_s3_bucket.data` - weak S3 bucket without explicit KMS, versioning, logging, or Public Access Block.
7. `aws_iam_policy.administrative_shadow` - wildcard administrative IAM policy.
8. `aws_instance.compound` - public EC2 instance with weak metadata, storage, and monitoring controls.

Data sources do not count toward the resource total.

## Critical Misconfigurations

The main critical/high signals are:

| ID | Resource | Expected issue |
|---|---|---|
| GT-001 | `aws_subnet.public` | subnet auto-assigns public IPv4 addresses |
| GT-002 | `aws_default_route_table.public` | default route to Internet gateway |
| GT-003 | `aws_security_group.compound` | all TCP ports open to `0.0.0.0/0` |
| GT-004 | `aws_security_group.compound` | public SSH on TCP/22 |
| GT-005 | `aws_security_group.compound` | public RDP on TCP/3389 |
| GT-006 | `aws_security_group.compound` | unrestricted egress |
| GT-007 | `aws_s3_bucket.data` | no explicit customer-managed KMS default encryption |
| GT-008 | `aws_s3_bucket.data` | S3 versioning not enabled |
| GT-009 | `aws_s3_bucket.data` | no bucket-level Public Access Block resource |
| GT-010 | `aws_s3_bucket.data` | S3 server access logging not enabled |
| GT-011 | `aws_iam_policy.administrative_shadow` | `Action = "*"` and `Resource = "*"` |
| GT-012 | `aws_instance.compound` | EC2 public IPv4 address |
| GT-013 | `aws_instance.compound` | IMDSv2 not required |
| GT-014 | `aws_instance.compound` | EC2 root EBS encryption disabled |
| GT-015 | `aws_instance.compound` | detailed monitoring disabled |

## Expected Policy Result

Because this version is meant to score worse, the custom policy result is now:

| Policy file | Expected result | Reason |
|---|---|---|
| `aws_security.rego` | FAIL | public SSH and RDP are exposed through `aws_security_group.compound` |
| `tagging.rego` | PASS | all 8 managed `aws_*` resources include local `Environment` and `Owner` tags |
| `compliance.rego` | FAIL | `aws_iam_policy.administrative_shadow` contains `Action = "*"` and `Resource = "*"` |

## Expected Scanner Findings

Representative expected Checkov IDs include:

- `CKV_AWS_130`
- `CKV_AWS_24`
- `CKV_AWS_25`
- `CKV_AWS_260`
- `CKV_AWS_382`
- `CKV_AWS_145`
- `CKV_AWS_21`
- `CKV2_AWS_6`
- `CKV_AWS_18`
- `CKV_AWS_290`
- `CKV_AWS_355`
- `CKV_AWS_88`
- `CKV_AWS_79`
- `CKV_AWS_8`
- `CKV_AWS_126`

Exact scanner IDs can vary by Checkov/Prowler version, so
`evaluation/expected-findings.json` separates primary expected failures from
version-dependent observations.

## Why This Should Score Worse

The resource count is lower than before, but the number and severity of findings
is higher. This increases risk density:

- 8 resources instead of 11;
- multiple critical network exposure findings;
- one critical IAM least-privilege failure;
- public EC2 reachability;
- weak S3 controls;
- weak EC2 metadata, encryption, and monitoring controls.

## Safety

Use only in an isolated MSc research AWS account. This repository is
intentionally insecure and should be destroyed after evidence collection.
