# TF-05 — Compound / Realistic High-Risk Scenario

Flagship controlled evaluation repository for the MSc IaC Security Framework.

## Objective

TF-05 evaluates whether the framework can reason about **compound cloud risk**
rather than treating every scanner finding as an independent issue.

The main case-study path combines:

1. an Internet-routed subnet;
2. an EC2 instance with a public IPv4 address;
3. SSH and HTTP exposed through its security group;
4. an EC2 instance role with `Action = "*"` and `Resource = "*"`;
5. a weakly protected S3 bucket;
6. missing VPC/S3 logging controls; and
7. deliberately missing governance tags on the S3 bucket.

At the same time, several EC2 controls remain secure. This prevents TF-05 from
becoming an unrealistic "everything fails" repository.

## Region

All regional AWS resources are restricted to **`us-east-1`**.

IAM is an AWS global service, but all Terraform operations use the same
`us-east-1` provider configuration.

## Trivy

Trivy is intentionally **not used** in the current evaluation design.

## Resource count

TF-05 deliberately uses **11 Terraform resources**:

1. VPC
2. subnet
3. Internet Gateway
4. route table
5. route table association
6. security group
7. S3 bucket
8. IAM role
9. IAM inline role policy
10. IAM instance profile
11. EC2 instance

The count is one above the original 8–10 target because the instance profile is
required to attach the IAM role to EC2. The IAM policy is kept as a separate
`aws_iam_role_policy` resource rather than using the provider's deprecated
`inline_policy` block.

## Primary intentional ground truth

### Network

**GT-001 — Public SSH**

- TCP/22 from `0.0.0.0/0`
- Checkov: `CKV_AWS_24`
- Custom Rego: `CUSTOM_AWS_001`
- Prowler: `ec2_securitygroup_allow_ingress_from_internet_to_tcp_port_22`

**GT-002 — Public HTTP**

- TCP/80 from `0.0.0.0/0`
- Checkov: `CKV_AWS_260`
- No dedicated equivalent rule exists in the current custom Rego set.

**GT-003 — Unrestricted egress**

- all outbound protocols/ports to `0.0.0.0/0`
- Checkov: `CKV_AWS_382`

**GT-004 — EC2 public IPv4 address**

- `associate_public_ip_address = true`
- Checkov: `CKV_AWS_88`

The subnet itself has `map_public_ip_on_launch = false`, so the public-IP
finding is attributable to the EC2 configuration rather than subnet-wide
automatic assignment.

### Storage

**GT-005 — No explicit KMS-backed S3 encryption**

- Checkov: `CKV_AWS_145`
- Prowler: `s3_bucket_kms_encryption`

Modern S3 still applies baseline SSE-S3 to new objects. Therefore this should be
reported as a missing explicit KMS control, not as literal unencrypted storage.

**GT-006 — S3 versioning not enabled**

- Checkov: `CKV_AWS_21`
- Record the exact Prowler versioning check produced by the installed version.

**GT-007 — No bucket-level Public Access Block resource**

- Checkov graph check: `CKV2_AWS_6`
- Runtime results may be affected by account-level S3 Block Public Access.

**GT-008 — S3 server access logging missing**

- Checkov: `CKV_AWS_18`
- Prowler: `s3_bucket_server_access_logging_enabled`

**GT-009 — Required governance tags omitted on S3**

- `Environment` omitted
- `Owner` omitted
- Current custom policies: `CUSTOM_TAG_001`, `CUSTOM_TAG_002`

### IAM

**GT-010 / GT-011 — Administrative inline policy**

The EC2 role is granted:

```json
{
  "Effect": "Allow",
  "Action": "*",
  "Resource": "*"
}
```

Expected/likely Checkov controls include:

- `CKV_AWS_290` — unconstrained write access
- `CKV_AWS_355` — wildcard resource for restrictable actions

Prowler provides:

- `iam_inline_policy_no_administrative_privileges`
- additional privilege-escalation checks may also fail

## Monitoring weakness

TF-05 intentionally does **not** create VPC Flow Logs. Checkov can therefore
report `CKV2_AWS_11`.

S3 server access logging is also omitted (`GT-008`).

This provides a compound-risk dimension that relates directly to forensic
readiness: the same environment has elevated exposure and reduced visibility.

## Secure controls retained

The EC2 instance deliberately keeps these controls secure:

- no SSH key pair is created;
- no `user_data` or web application is installed;
- IMDSv2 is required;
- root EBS encryption is enabled;
- the root disk is deleted on termination;
- detailed EC2 monitoring is enabled;
- EBS optimization is enabled;
- the subnet does not automatically assign public IPs;
- all security-group rules include descriptions;
- normal resources include both `Environment` and `Owner` tags.

The absence of a key pair means the public SSH rule is an observable network
misconfiguration without deliberately provisioning usable SSH credentials.

## Compound-risk interpretation

The most important TF-05 analysis should not be:

> "There were N findings."

Instead, show the relationship:

```text
Internet route
    ↓
Public EC2 IPv4
    ↓
SSH/HTTP-open security group
    ↓
EC2 workload
    ↓
Administrative IAM instance role
    ↓
Weakly protected S3 / broader AWS permissions

Meanwhile:
- VPC Flow Logs absent
- S3 access logging absent
```

This is the flagship qualitative case because several independent control
failures combine into materially greater risk.

## Current custom-policy limitation to record

The framework's current tagging policy checks all Terraform `aws_*` resource
blocks for `Environment` and `Owner` keys. Some Terraform resources, such as
route-table associations and IAM inline-policy resources, do not expose normal
resource tags.

If the policy flags these resource types, classify them separately as a
**custom-policy applicability/false-positive observation**, not as part of the
primary TF-05 ground truth.

This is useful qualitative evidence about policy precision.

## Cost controls

- `t3.micro` by default
- 8 GiB gp3 root disk
- T3 CPU credits set to `standard`
- no NAT Gateway
- no Elastic IP resource
- no RDS
- no load balancer
- no EKS
- no customer-managed KMS key
- empty S3 bucket with `force_destroy = true`

Destroy all resources after runtime evidence collection.

## Recommended measurements

For each of three runs, retain:

- Checkov finding count and severity distribution
- custom-policy findings
- unique/enriched findings
- pre-deployment risk score
- runtime/Prowler findings
- post-deployment risk score
- static/runtime correspondence
- stage execution durations
- cleanup result and residual-resource count
- resource-level evidence linked to the same `SCAN_ID`

## Safety

This repository is intentionally insecure and is only for the isolated MSc
research AWS account. Do not deploy it in production or a shared account.
