# TF-05 Scenario Definition

## Research Question

Can the framework classify a compact Terraform repository as high or critical
risk when only 8 resources create many severe findings?

## Resource Inventory

The scenario keeps **8 AWS resources**:

| # | Resource | Security role in scenario |
|---|---|---|
| 1 | `aws_vpc.main` | base VPC |
| 2 | `aws_subnet.public` | public-IP-on-launch subnet |
| 3 | `aws_internet_gateway.main` | Internet path |
| 4 | `aws_default_route_table.public` | default route to Internet |
| 5 | `aws_security_group.compound` | public SSH/RDP/all TCP and unrestricted egress |
| 6 | `aws_s3_bucket.data` | missing S3 hardening controls |
| 7 | `aws_iam_policy.administrative_shadow` | wildcard admin policy |
| 8 | `aws_instance.compound` | public instance with reduced hardening |

## Expected Misconfigurations

Primary expected misconfigurations:

- subnet auto-assigns public IPv4 addresses;
- default route table sends traffic to an Internet gateway;
- security group allows all TCP ports from `0.0.0.0/0`;
- SSH and RDP are publicly reachable;
- security group allows unrestricted outbound traffic;
- S3 bucket lacks explicit KMS encryption, versioning, Public Access Block, and server access logging;
- IAM policy grants `Action = "*"` and `Resource = "*"`;
- EC2 instance has a public IPv4 address, optional IMDSv2, unencrypted root EBS, and disabled detailed monitoring.

## Expected Custom Policy Outcome

Expected custom policy result:

- FAIL: `aws_security.rego`
- PASS: `tagging.rego`
- FAIL: `compliance.rego`

Expected policy IDs:

- `CUSTOM_AWS_001` for public SSH;
- `CUSTOM_AWS_002` for public RDP;
- `CUSTOM_IAM_001` for wildcard IAM administrator policy.

`CUSTOM_TAG_001` and `CUSTOM_TAG_002` should pass because every managed
`aws_*` resource has local `Environment` and `Owner` tags.

## Measurement Notes

Record these outputs for each run:

- Checkov finding count and severity distribution;
- expected versus observed custom-policy pass/fail result;
- normalized finding IDs;
- pre-deployment score;
- runtime/Prowler correspondence where deployed;
- cleanup result and residual resource count.

## Interpretation

This is intentionally a dense critical edge case. It should not look moderate:
the resource count is small, while the number of critical/high misconfigurations
is high.
