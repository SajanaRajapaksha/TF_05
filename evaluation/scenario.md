# TF-05 Scenario Definition

## Research question

Can the framework preserve and explain the relationship between multiple
security weaknesses that coexist in one deployable cloud configuration?

## Compound-risk dimensions

- network exposure;
- public compute reachability;
- excessive IAM privilege;
- weak storage protection;
- inadequate monitoring/forensic visibility; and
- governance/tagging violations.

## Controlled secure controls

EC2 disk encryption, IMDSv2, detailed monitoring, EBS optimization, subnet
public-IP defaults, and rule descriptions remain secure.

## Primary comparison

TF-05 should be compared with TF-01 through TF-04 to determine whether:

- finding count increases;
- severity shifts upward;
- pre-deployment security score decreases;
- runtime findings confirm source-level weaknesses;
- the score model responds more strongly to combined HIGH/CRITICAL findings;
- cleanup remains reliable as resource count and dependency depth increase.

## Repetition

Recommended: 3 independent runs using distinct SCAN_ID values.

## Important runtime interpretation

The EC2 instance has a public IPv4 address and an Internet route, so its
security-group exposure is not merely theoretical. However, the repository does
not provision an SSH key pair or an application server. This preserves the
runtime network-control signal while limiting unnecessary operational exposure.

The EC2 instance profile attaches the intentionally administrative IAM role to
the workload. Therefore the IAM and network findings can be analysed as an
interacting risk chain.
