# TF-05 Scenario Definition

## Research Question

Can the framework handle a deliberately worse Terraform repository where many
critical or high-impact IaC weaknesses exist, while custom policy validation is
controlled to exactly **2 passed policy groups** and **1 failed policy group**?

## Resource Inventory

The scenario keeps **11 AWS resources**:

| # | Resource | Security role in scenario |
|---|---|---|
| 1 | `aws_vpc.main` | base VPC |
| 2 | `aws_subnet.public` | public-IP-on-launch subnet |
| 3 | `aws_internet_gateway.main` | Internet path |
| 4 | `aws_default_route_table.public` | default route to Internet |
| 5 | `aws_network_acl.wide_open` | all IPv4 ingress/egress |
| 6 | `aws_security_group.compound` | public HTTP/HTTPS and all egress |
| 7 | `aws_s3_bucket.data` | missing S3 hardening controls |
| 8 | `aws_iam_role.ec2_role` | EC2 trust role |
| 9 | `aws_iam_policy.administrative_shadow` | wildcard admin policy |
| 10 | `aws_iam_instance_profile.ec2` | EC2 profile |
| 11 | `aws_instance.compound` | public instance with reduced hardening |

## Expected Misconfigurations

Primary expected misconfigurations:

- public subnet auto-assigns IPv4 addresses;
- default route table sends traffic to an Internet gateway;
- network ACL allows all inbound and outbound IPv4 traffic;
- security group allows public HTTP/HTTPS and unrestricted egress;
- S3 bucket lacks explicit KMS encryption, versioning, Public Access Block, and server access logging;
- IAM policy grants `Action = "*"` and `Resource = "*"`;
- EC2 instance has a public IPv4 address, optional IMDSv2, unencrypted root EBS, and disabled detailed monitoring.

## Expected Custom Policy Outcome

Expected custom policy result:

- PASS: `aws_security.rego`
- PASS: `tagging.rego`
- FAIL: `compliance.rego`

The failure should map to `CUSTOM_IAM_001` on
`aws_iam_policy.administrative_shadow`.

The AWS security policy should pass because there is no public SSH ingress, no
public RDP ingress, and no public S3 ACL. The tagging policy should pass because
every managed `aws_*` resource has local `Environment` and `Owner` tags.

## Measurement Notes

Record these outputs for each run:

- Checkov finding count and severity distribution;
- expected versus observed custom-policy pass/fail result;
- normalized finding IDs;
- pre-deployment score;
- runtime/Prowler correspondence where deployed;
- cleanup result and residual resource count.

## Interpretation

This is an edge case: the Terraform should be obviously risky to scanners, but
the custom policy result should remain narrow and explainable. That lets the
framework demonstrate that scanner severity and policy pass/fail status are
related signals, not the same signal.
