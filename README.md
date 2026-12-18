# PhotoShare | AWS deployment with Terraform

This project showcases automated Infrastructure as Code (IaC) deployment using Terraform with a CI/CD pipeline via GitHub Actions.

[![Terraform CI](https://github.com/muradhoury/photoshare-terraform-cicd/actions/workflows/terraform-validate.yml/badge.svg?branch=main)](https://github.com/muradhoury/photoshare-terraform-cicd/actions/workflows/terraform-validate.yml)

## Project Overview

Terraform creates a PhotoShare test environment in AWS Oregon (`us-west-2`) with the following resources.

- **Amazon VPC** with two public and two private subnets across two Availability Zones
- **Application Load Balancer** to distribute web traffic
- **EC2 Auto Scaling** with two web servers that can scale to three
- **Amazon RDS** for a private PostgreSQL database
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

**Lab results** · Terraform created 32 resources, the load balancer returned the expected web page, and teardown left zero resources in Terraform state.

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
├── docs/
│   ├── setup.md                     # AWS deployment guide
│   ├── evidence.md                  # Test results and troubleshooting
│   └── pipeline.svg                 # Pipeline diagram
├── screenshots/                     # S3 state-locking evidence
└── README.md                        # Overview and quick start
```

## Explore the project

- [View test results and troubleshooting](docs/evidence.md)
- [Set up the optional AWS deployment](docs/setup.md)

**Current status** · The lab is offline. Code checks are active in this repository. AWS jobs are disabled by default.
