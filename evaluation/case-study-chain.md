# TF-05 Qualitative Case-Study Chain

Use this file as the structure for the Chapter 6 critical edge-case write-up.

## Step 1 - Terraform Source

Capture snippets showing:

- exactly 8 `aws_*` resource blocks;
- `aws_subnet.public` with automatic public IPv4 assignment;
- `aws_default_route_table.public` routing `0.0.0.0/0` to the Internet gateway;
- `aws_security_group.compound` allowing all TCP ports from `0.0.0.0/0`;
- public SSH and RDP exposure;
- unrestricted outbound security-group traffic;
- `aws_s3_bucket.data` without explicit KMS, versioning, logging, or Public Access Block resources;
- `aws_iam_policy.administrative_shadow` with `Action = "*"` and `Resource = "*"`;
- `aws_instance.compound` with public IP, optional IMDSv2, unencrypted root disk, and monitoring disabled;
- `Environment` and `Owner` tags on every managed `aws_*` resource.

## Step 2 - Static Findings

For each ground-truth item, record:

- Checkov ID;
- custom-policy ID where applicable;
- normalized finding ID;
- severity after enrichment;
- resource address;
- evidence hash/path.

## Step 3 - Custom Policy Validation

Expected policy-group result:

| Policy group | Expected | Evidence |
|---|---|---|
| AWS security | FAIL | public SSH and public RDP |
| Tagging | PASS | all `aws_*` resources have `Environment` and `Owner` tags |
| Compliance | FAIL | wildcard IAM policy on `aws_iam_policy.administrative_shadow` |

## Step 4 - Pre-Deployment Risk Decision

Record:

- total findings;
- severity distribution;
- critical/high count;
- unknown count;
- pre-deployment risk score;
- suggested authorization decision;
- research-exception evidence if deployment proceeds.

## Step 5 - Runtime Correspondence

Map deployed AWS IDs back to Terraform addresses and record Prowler results.

Suggested table:

| Ground truth | Terraform | Checkov | Rego | Prowler | Classification |
|---|---|---|---|---|---|
| GT-004 | FAIL | FAIL | FAIL | VERIFY | STATIC_POLICY_CONFIRMED |
| GT-005 | FAIL | FAIL | FAIL | VERIFY | STATIC_POLICY_CONFIRMED |
| GT-011 | FAIL | VERIFY | FAIL | VERIFY | STATIC_POLICY_CONFIRMED |

Fill the remaining rows with actual experiment outputs.

## Step 6 - Edge-Case Interpretation

Explain why this should produce worse risk than the previous TF-05 version:

1. Resource count is reduced from 11 to 8.
2. Public SSH and RDP create direct custom AWS policy failures.
3. Wildcard IAM permissions create a critical compliance policy failure.
4. EC2 and S3 add additional high-risk scanner findings.

## Step 7 - Cleanup

Capture:

- Terraform destroy result;
- number of created resources;
- number destroyed;
- residual resource count;
- cleanup evidence hash.

A successful run should end with zero residual experiment resources.
