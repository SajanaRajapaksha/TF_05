# TF-05 Qualitative Case-Study Chain

Use this file as the structure for the Chapter 6 critical edge-case write-up.

## Step 1 - Terraform Source

Capture snippets showing:

- `aws_subnet.public` with automatic public IPv4 assignment;
- `aws_default_route_table.public` routing `0.0.0.0/0` to the Internet gateway;
- `aws_network_acl.wide_open` allowing all IPv4 ingress and egress;
- `aws_security_group.compound` allowing public HTTP/HTTPS but not SSH/RDP;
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
| AWS security | PASS | no public SSH/RDP/S3 ACL |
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
| GT-010 | FAIL | VERIFY | FAIL | VERIFY | STATIC_POLICY_CONFIRMED |
| GT-011 | FAIL | FAIL | N/A | VERIFY | STATIC_AND_RUNTIME |

Fill the remaining rows with actual experiment outputs.

## Step 6 - Edge-Case Interpretation

Explain why this repo is intentionally awkward for the framework:

1. Scanner posture is severe because network, S3, IAM, and EC2 weaknesses coexist.
2. Custom policy posture is narrow because only compliance should fail.
3. Tagging is clean despite the repo being insecure.
4. AWS security Rego passes because the risky network design avoids its specific SSH/RDP/S3-ACL rules.

## Step 7 - Cleanup

Capture:

- Terraform destroy result;
- number of created resources;
- number destroyed;
- residual resource count;
- cleanup evidence hash.

A successful run should end with zero residual experiment resources.
