# TF-05 - Critical Edge-Case Repository

TF-05 is a deliberately worse Terraform repository for the MSc IaC Security
Framework. It keeps the original **11 Terraform AWS resources**, but changes the
scenario into a controlled edge case with many serious scanner findings and a
precise custom-policy result:

- `aws_security.rego`: expected pass
- `tagging.rego`: expected pass
- `compliance.rego`: expected fail

The misconfigurations are intentionally chosen to remain Terraform-plan and
AWS-apply viable. This repo avoids impossible combinations such as invalid S3
ACL ownership-control conflicts or unsupported tags on non-taggable resources.

## Resource Count

TF-05 contains exactly **11 managed AWS resources**:

1. `aws_vpc.main` - experiment VPC with DNS enabled.
2. `aws_subnet.public` - public subnet with `map_public_ip_on_launch = true`.
3. `aws_internet_gateway.main` - Internet gateway for the VPC.
4. `aws_default_route_table.public` - default route table with `0.0.0.0/0` routed to the Internet gateway.
5. `aws_network_acl.wide_open` - subnet NACL allowing all IPv4 ingress and egress.
6. `aws_security_group.compound` - public HTTP/HTTPS ingress and unrestricted outbound traffic.
7. `aws_s3_bucket.data` - weak S3 bucket without explicit KMS, versioning, logging, or bucket Public Access Block.
8. `aws_iam_role.ec2_role` - EC2 trust role.
9. `aws_iam_policy.administrative_shadow` - standalone wildcard administrative IAM policy.
10. `aws_iam_instance_profile.ec2` - instance profile for the EC2 role.
11. `aws_instance.compound` - public EC2 instance with weaker hardening controls.

Data sources do not count toward the resource total.

## Intentional Misconfigurations

The expected high-risk posture comes from these plan-valid weaknesses:

| ID | Resource | Expected issue |
|---|---|---|
| GT-001 | `aws_subnet.public` | subnet auto-assigns public IPv4 addresses |
| GT-002 | `aws_default_route_table.public` | default route to Internet gateway |
| GT-003 | `aws_network_acl.wide_open` | all IPv4 ingress and egress allowed |
| GT-004 | `aws_security_group.compound` | HTTP/HTTPS open to `0.0.0.0/0` and unrestricted egress |
| GT-006 | `aws_s3_bucket.data` | no explicit customer-managed KMS default encryption |
| GT-007 | `aws_s3_bucket.data` | S3 versioning not enabled |
| GT-008 | `aws_s3_bucket.data` | no bucket-level Public Access Block resource |
| GT-009 | `aws_s3_bucket.data` | S3 server access logging not enabled |
| GT-010 | `aws_iam_policy.administrative_shadow` | `Action = "*"` and `Resource = "*"` |
| GT-011 | `aws_instance.compound` | EC2 public IPv4 address explicitly assigned |
| GT-012 | `aws_instance.compound` | IMDSv2 not required |
| GT-013 | `aws_instance.compound` | root EBS encryption disabled |
| GT-014 | `aws_instance.compound` | detailed monitoring disabled |

## Expected Policy Result

The custom Rego result should be **2 policy groups passed and 1 policy group
failed**.

| Policy file | Expected result | Reason |
|---|---|---|
| `aws_security.rego` | PASS | no public SSH, no public RDP, and no public S3 ACL |
| `tagging.rego` | PASS | every managed `aws_*` resource has local `Environment` and `Owner` tags |
| `compliance.rego` | FAIL | `aws_iam_policy.administrative_shadow` contains `Action = "*"` and `Resource = "*"` |

The IAM policy is left as a standalone policy. That keeps the critical
least-privilege policy failure without adding a non-taggable IAM attachment
resource that would accidentally fail the tagging policy.

## Expected Scanner Findings

Checkov is expected to report findings around public networking, unrestricted
egress, weak S3 controls, wildcard IAM policy permissions, public EC2 exposure,
IMDSv1 compatibility, unencrypted EC2 root storage, and disabled detailed
monitoring.

Representative expected Checkov IDs include:

- `CKV_AWS_130`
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

## Secure Controls Retained

Even though this is intentionally bad, a few controls stay bounded so it remains
a useful research fixture:

- no public SSH ingress;
- no public RDP ingress;
- no public S3 ACL;
- no SSH key pair;
- no EC2 `user_data`;
- small `t3.micro` instance by default;
- 8 GiB gp3 root disk;
- all managed resources tagged with `Environment` and `Owner`.

## Safety

Use only in an isolated MSc research AWS account. The repo is intentionally
insecure and should be destroyed after evidence collection.
