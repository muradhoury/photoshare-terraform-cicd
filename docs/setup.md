# Optional AWS deployment

[Quick start](../README.md) · [Test results](evidence.md)

Skip this guide for local validation. Running the lab can incur AWS charges. Use disposable data only.

## 1. Prepare AWS

Use the Oregon region (`us-west-2`). These items must exist before deployment.

| Item | Setup |
| --- | --- |
| Terraform state | Create a private S3 bucket. Enable versioning and block all public access. The [backend](../backend.tf) handles state locking. |
| Application storage | Use an enabled KMS key in Oregon. Terraform creates a separate bucket for the application. |
| EC2 | Verify that the instance profile `photoshare-project2-ec2` exists. The [launch template](../autoscaling.tf) uses this exact name. |
| GitHub access | Configure GitHub OIDC so workflows can obtain temporary AWS credentials. Use separate roles for planning and deployment. |

Use the exact subject prefix from **GitHub Settings → Actions → OIDC** and the audience `sts.amazonaws.com`.

- **Planning role** — Append `:ref:refs/heads/main`. Allow infrastructure and state reads plus lock file management.
- **Deployment role** — Append `:environment:production`. Name the role `photoshare-project3-deploy-role`. Allow lab changes, state updates and lock management. Limit role passing to the EC2 role.

## 2. Configure GitHub

In **Settings → Environments → production**, allow only `main`, require approval and disable administrator bypass.

Add these values under **Settings → Secrets and variables → Actions**, except for the deployment role, which belongs in the production environment.

| Secret | Value |
| --- | --- |
| `AWS_PLAN_ROLE_ARN` | Planning role ARN |
| `TF_STATE_BUCKET` | State bucket name |
| `TF_KMS_KEY_ARN` | Application key ARN |
| `AWS_DEPLOY_ROLE_ARN` | Deployment role ARN, saved in `production` |

## 3. Preview and deploy

1. Set the repository variable `PHOTOSHARE_PLAN_ENABLED` to `true`. Push to `main` and review **Actions → Terraform Plan**. An empty lab should show 32 additions.
2. After reviewing costs and permissions, set `PHOTOSHARE_DEPLOY_ENABLED` to `true`.
3. Replace the contents of [the request file](../.github/photoshare-request.txt) with `DEPLOY PhotoShare lab`. Use that exact text as the entire commit message on `main`.
4. Review the commit under **Actions → PhotoShare lab lifecycle** and approve the deployment. After approval, the workflow creates a fresh plan, checks it against the allowed resources and applies it.
5. Check that the HTTP test passes. If it fails, AWS resources may still be running.

## 4. Remove the lab

The database skips its final snapshot. Save any needed data first. Objects and old versions in the application bucket can block teardown.

Repeat the request and approval steps with `DESTROY PhotoShare lab` in both the file and commit message. Confirm that Terraform reports empty state, then check the [AWS inventory](evidence.md#cleanup). Turn both variables off. Keep the state bucket available for recovery.
