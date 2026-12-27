# PhotoShare | AWS infrastructure and application delivery

This project showcases automated Infrastructure as Code (IaC) deployment using Terraform with a CI/CD pipeline via GitHub Actions.

[![Terraform CI](https://github.com/muradhoury/photoshare-terraform-cicd/actions/workflows/terraform-validate.yml/badge.svg?branch=main)](https://github.com/muradhoury/photoshare-terraform-cicd/actions/workflows/terraform-validate.yml)

## Project Overview

**Application recovery.** After a controlled EC2 deployment failure, AWS CodePipeline automatically restored the previous release. The live gallery and version endpoint both returned the original commit. [View the rollback diagram and screenshots](docs/rollback.md).

**Infrastructure test.** GitHub Actions provisioned 32 Terraform resources, verified an HTTP response through the load balancer and removed the Terraform-managed lab resources after a separate approval.

[Pipeline diagram](#how-it-works) · [Key Engineering Decisions](#key-engineering-decisions) · [Workflow runs and evidence](#workflow-runs-and-evidence) · [Troubleshooting](docs/evidence.md#troubleshooting)

Terraform creates a PhotoShare test environment in AWS Oregon (`us-west-2`) with the following resources.

- **Amazon VPC** with two public and two private subnets across two Availability Zones
- **Application Load Balancer** to distribute web traffic
- **EC2 Auto Scaling** with two web servers that can scale to three
- **Amazon RDS** for a private Single-AZ PostgreSQL database
- **Amazon S3** for encrypted, versioned file storage
- **Amazon CloudWatch** with five alarms for the web servers, load balancer and database

## Prerequisites

For the local checks, install both tools below. No AWS account is required.

1. **Git** to download the repository
2. **Terraform 1.10 or newer** to initialize and validate the configuration

**Optional AWS deployment** requires an AWS account with permission to create the lab resources and a GitHub repository with Actions enabled. Follow the [AWS setup guide](docs/setup.md) to configure the state bucket, encryption key and access roles.

## Quick start

**1. Download the project**

```bash
git clone https://github.com/muradhoury/photoshare-terraform-cicd.git
cd photoshare-terraform-cicd
```

**2. Check the configuration**

```bash
terraform init -backend=false
terraform validate
```

Look for `Success! The configuration is valid.`

That completes the local check. These commands create no AWS resources.

## How it works

![The three stages of the PhotoShare pipeline](docs/pipeline.svg)

Pull requests to `main` trigger Terraform checks. Deploying or removing the AWS lab requires manual approval.

## Key Engineering Decisions

| Decision | Reason |
| --- | --- |
| Validate pull requests without AWS credentials | Formatting and configuration errors can be caught before a workflow needs access to AWS. |
| Separate planning and deployment roles | The preview job can inspect infrastructure without receiving deployment permissions. OIDC supplies temporary credentials. |
| Require approval for deployment and teardown | The reviewer approves the operation. The workflow then creates a fresh plan, checks the requested actions and resource addresses, and applies that same saved plan. |
| Store state in versioned S3 with locking | Separate runners share state. Locking prevents simultaneous writers, and version history records when the lock was released. |

## Workflow runs and evidence

The December 26 teardown ran in this repository. The earlier deployment and teardown links point to the original Terraform repository.

| Check | Recorded result |
| --- | --- |
| [December 26 teardown](https://github.com/muradhoury/photoshare-terraform-cicd/actions/runs/52025286223) | The approved destroy job applied the plan and verified that Terraform state contained no resources. |
| [Standalone validation](https://github.com/muradhoury/photoshare-terraform-cicd/actions/runs/50225393463) | Formatting, provider lock and Terraform validation checks passed. |
| [Earlier deployment](https://github.com/muradhoury/photoshare-aws-terraform/actions/runs/50198250693) | The load balancer returned the expected Apache demonstration page. |
| [Earlier teardown](https://github.com/muradhoury/photoshare-aws-terraform/actions/runs/50206759490) | Terraform state was empty. [Eight regional inventory checks](docs/evidence.md#cleanup) returned zero matches. |
| [S3 lock history](screenshots/project-3-terraform-state-locking.png) | The lock file appeared and was released three seconds later. |

**Scope.** The HTTP check covered the web page only. Photo uploads and database transactions were outside the test. The planning role's updated read permissions still need a live retest.

**Application recovery test · December 26, 2026.** CodePipeline automatically rolled back a failed EC2 release to `60028c3`. Both the live gallery and its version endpoint returned the original commit. [See the release diagram and rollback evidence](docs/rollback.md).

## Project Structure

Run Terraform from the repository root. GitHub Actions workflows are in `.github/workflows/`.

```text
photoshare-terraform-cicd/
├── .github/
│   ├── workflows/
│   │   ├── terraform-validate.yml   # Check formatting and validate code
│   │   ├── terraform-plan.yml       # Preview infrastructure changes
│   │   ├── aws-oidc-check.yml       # Verify AWS and S3 access
│   │   ├── production-oidc-check.yml# Verify the deployment role
│   │   └── photoshare-lab.yml       # Deploy or remove the lab
│   └── photoshare-request.txt       # Request a deployment or teardown
├── main.tf                          # Network, security groups and load balancer
├── autoscaling.tf                   # EC2 instances and scaling policy
├── database.tf                      # PostgreSQL on Amazon RDS
├── storage.tf                       # S3 application storage and encryption
├── monitoring.tf                    # CloudWatch alarms
├── backend.tf                       # S3 remote state and locking
├── variables.tf                     # Terraform inputs
├── terraform.tfvars.example         # Sample input values
├── .terraform.lock.hcl              # Provider versions and checksums
├── .gitignore                       # Files excluded from Git
├── release/                         # CloudFormation, CodeBuild, site and EC2 deployment hooks
├── docs/
│   ├── rollback.md                  # Release architecture and recovery drill
│   ├── setup.md                     # AWS deployment guide
│   ├── evidence.md                  # Test results and troubleshooting
│   └── pipeline.svg                 # Pipeline diagram
├── screenshots/                     # State locking and recovery evidence
└── README.md                        # Overview and quick start
```

## Explore the project

- [View test results and troubleshooting](docs/evidence.md)
- [Set up the optional AWS deployment](docs/setup.md)

**Lab status** · The lab is offline. The CloudFormation stack and deployment artifact bucket were deleted. The Terraform state bucket was retained. Review the [cleanup sequence](docs/rollback.md#cleanup) before removing the lab.
