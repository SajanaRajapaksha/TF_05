# TF-05 Qualitative Case-Study Chain

Use this file as the structure for the Chapter 6 flagship qualitative case.

## Step 1 — Terraform source

Capture screenshots/snippets showing:

- EC2 public IP enabled;
- security-group SSH/HTTP exposure;
- unrestricted egress;
- IAM `Action="*"` and `Resource="*"`;
- S3 missing versioning/KMS/logging/Public Access Block;
- missing S3 governance tags.

## Step 2 — Static findings

For each ground-truth item, record:

- Checkov ID;
- custom-policy ID where applicable;
- normalized finding ID;
- severity after enrichment;
- resource address;
- evidence hash/path.

## Step 3 — Pre-deployment risk decision

Record:

- total findings;
- severity distribution;
- unknown count;
- pre-deployment risk score;
- suggested authorization decision;
- research-exception evidence if deployment proceeds.

## Step 4 — Runtime correspondence

Map deployed AWS IDs back to Terraform addresses and record Prowler results.

Suggested table:

| Ground truth | Terraform | Checkov | Rego | Prowler | Classification |
|---|---|---|---|---|---|
| GT-001 | FAIL | FAIL | FAIL | FAIL | STATIC_AND_RUNTIME |
| ... | ... | ... | ... | ... | ... |

Do not pre-fill the remaining rows; use actual experiment outputs.

## Step 5 — Compound interpretation

Explain why the combination matters:

1. Internet reachability increases the opportunity for workload compromise.
2. The workload carries an administrative IAM role, increasing blast radius.
3. Weak S3 controls increase data/resilience exposure.
4. Missing VPC/S3 logging reduces forensic visibility.

The framework should therefore preserve the individual findings **and** make it
possible to explain their relationship through a common SCAN_ID and deployed
resource inventory.

## Step 6 — Policy precision observation

If CUSTOM_TAG_001/CUSTOM_TAG_002 report non-taggable Terraform resources,
record these separately as applicability false positives. This provides a
useful qualitative limitation of custom Policy-as-Code.

## Step 7 — Cleanup

Capture:

- Terraform destroy result;
- number of created resources;
- number destroyed;
- residual resource count;
- cleanup evidence hash.

A successful flagship case should end with zero residual experiment resources.
