# PhotoShare | Terraform CI/CD on AWS

I built a GitHub Actions pipeline to provision a disposable AWS lab, test its public endpoint and remove the infrastructure through a separate approved request. The lab deployed **32 Terraform resources** in Oregon. After teardown, Terraform returned an empty state and eight regional inventory checks returned zero matches.

**Current status** · Lab removed. This standalone repository runs credential-free validation on pull requests and pushes to `main`. AWS jobs require explicit configuration. The linked runs below were recorded in the original repository before this project moved.

## Pipeline

```mermaid
flowchart TD
  A["Pull request or push to main"] --> B["Format, provider lock and validation checks"]
  C["Push to main with planning enabled"] --> D["OIDC planning role"] --> E["Terraform plan"]
  F["Explicit request on main"] --> G["Production environment approval"]
  G --> H["Verify current commit and assume deployment role"]
  H --> I["Check saved plan against 32 allowed addresses"]
  I --> J["Create lab and test HTTP endpoint"]
  I --> K["Remove lab and check empty state"]
  E -.-> L["Versioned S3 backend with native locking"]
  I -.-> L
```

The [lifecycle workflow](.github/workflows/photoshare-lab.yml) requires the request file and commit message to match. It rejects reruns and stale requests. It creates a fresh plan after approval, checks the allowed addresses and actions, then applies that same local file. The reviewer approves the operation before the plan is generated. The separate preview job does not supply the plan used for deployment.

## Evidence from December 17, 2026

| Check | Result |
| --- | --- |
| [Plan](https://github.com/muradhoury/photoshare-aws-terraform/actions/runs/50190447161) | Terraform proposed 32 additions. |
| [Deploy #3](https://github.com/muradhoury/photoshare-aws-terraform/actions/runs/50198250693) | The load balancer served the expected Apache demonstration page. This tested HTTP delivery only. |
| [Destroy #4](https://github.com/muradhoury/photoshare-aws-terraform/actions/runs/50206759490) | The deletion plan succeeded and Terraform listed no remaining resources. |

The web tier uses EC2 Auto Scaling behind an Application Load Balancer. The lab also provisions private PostgreSQL on RDS, versioned S3 storage with KMS encryption and CloudWatch alarms. The database skips its final snapshot. Use disposable data only.

### State locking

![S3 version history showing the Terraform lock file followed by its delete marker](screenshots/project-3-terraform-state-locking.png)

The lock was created at 16:14:38 PST and released three seconds later. The S3 backend retained six state versions encrypted with SSE-S3. The separate application key was scheduled for deletion after teardown.

### Cleanup audit

CloudShell returned zero matching EC2 instances in pending, running, stopping or stopped states, EBS volumes, Elastic IP allocations, ELBv2 load balancers, RDS instances, RDS DB snapshots, Auto Scaling groups and active or deleting NAT gateways in `us-west-2`. The state bucket and IAM roles were retained outside Terraform. Account credits can offset usage charges.

## Troubleshooting

- **Missing instance profile.** A successful plan missed a deleted EC2 profile. I recreated `photoshare-project2-ec2`, checked its role with `aws iam get-instance-profile` and verified the Systems Manager policy before deployment.
- **[Linux provider checksum](https://github.com/muradhoury/photoshare-aws-terraform/actions/runs/50197518972).** I reproduced initialization on Linux, added the missing provider checksum and kept the deployment lock file read-only. CI checks for changes during initialization.
- **[Refresh permissions](https://github.com/muradhoury/photoshare-aws-terraform/actions/runs/50206759511).** The plan role lacked VPC discovery and S3 public access block, versioning and encryption reads. I added a scoped policy to the planning role and removed a misplaced copy from the deployment role. Verification against live resources remains pending.

## Running this repository

For local validation with Terraform 1.10 or newer, run the following in a fresh checkout.

```sh
terraform fmt -check -recursive
terraform init -backend=false -input=false -lockfile=readonly
terraform validate
```

### Optional AWS setup

1. Protect `main` and require review of workflow changes. Configure a GitHub environment named `production` with required reviewers, administrator bypass disabled and only the `main` branch allowed. The environment name identifies an approval gate for this lab.
2. Use OIDC with audience `sts.amazonaws.com`. Restrict the planning role to this repository's exact subject for `refs/heads/main` and the deployment role to its exact `production` environment subject. Verify the repository and owner IDs if GitHub uses immutable subjects. Avoid wildcard trust. Retire obsolete trust before enabling access.
3. Use a dedicated private, versioned state bucket in Oregon. Grant the planning role state read and lock management, and the deployment role state write and lock management. Review [backend.tf](backend.tf) and avoid sharing a live state path with another pipeline.
4. Supply the existing EC2 profile name used in [autoscaling.tf](autoscaling.tf), an enabled Oregon KMS key and scoped IAM permissions. The lab retains the original profile name and application bucket prefix for compatibility. Check for naming conflicts and limit PassRole to the EC2 role. The deployment workflow expects `photoshare-project3-deploy-role`.
5. Configure repository secrets `AWS_PLAN_ROLE_ARN`, `TF_STATE_BUCKET`, `TF_KMS_KEY_ARN` and environment secret `AWS_DEPLOY_ROLE_ARN`. Set repository variable `PHOTOSHARE_PLAN_ENABLED` to `true` for push-based previews. Enable `PHOTOSHARE_DEPLOY_ENABLED` only after verifying all controls and reviewing AWS costs.
6. To request an operation, change `.github/photoshare-request.txt` on `main` and use the identical single-line commit message, either `DEPLOY PhotoShare lab` or `DESTROY PhotoShare lab`. Review the exact commit before approving. Destroy accepts only deletions within the allowlist. Review any bucket contents and versions before cleanup because forced bucket deletion is disabled.

Keep credentials, state, saved plans and private variables out of Git. The source [infrastructure project](https://github.com/muradhoury/photoshare-aws-terraform) remains separate.
