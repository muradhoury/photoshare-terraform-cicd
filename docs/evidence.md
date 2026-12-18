# Test results and troubleshooting

[Quick start](../README.md) · [AWS setup](setup.md)

The AWS lab ran on December 17, 2026, before Project 3 moved into this repository. The first link shows the standalone code check. The other two link to the original AWS runs.

| Run | Result |
| --- | --- |
| [Terraform CI](https://github.com/muradhoury/photoshare-terraform-cicd/actions/runs/50225393463) | Formatting, provider lock and validation checks passed without AWS credentials. |
| [Deploy #3](https://github.com/muradhoury/photoshare-aws-terraform/actions/runs/50198250693) | Terraform created 32 resources. The load balancer returned the expected Apache page. |
| [Destroy #4](https://github.com/muradhoury/photoshare-aws-terraform/actions/runs/50206759490) | Terraform removed the lab and confirmed empty state. |

The HTTP test checked the web page only. Photo uploads and database transactions were outside its scope.

## State locking

Terraform uses a lock file to prevent simultaneous changes. S3 recorded the lock at 4:14:38 PM Pacific and a delete marker three seconds later.

![S3 version history showing the lock and its release](../screenshots/project-3-terraform-state-locking.png)

## Cleanup

After teardown, eight checks in Oregon returned zero matches for active or stopped EC2 instances, EBS volumes, Elastic IPs, load balancers (ELBv2), RDS instances, RDS snapshots, Auto Scaling groups and active or deleting NAT gateways.

The state bucket and IAM roles remained. All six state versions used S3-managed encryption. The separate application key was scheduled for deletion.

## Troubleshooting

| Problem | Resolution |
| --- | --- |
| EC2 instance profile missing | Recreated the profile named in the launch template and verified its IAM role. |
| [Linux provider checksum missing](https://github.com/muradhoury/photoshare-aws-terraform/actions/runs/50197518972) | Added the verified Linux checksum without changing the provider version. The next deployment passed. |
| [Terraform could not read existing resources](https://github.com/muradhoury/photoshare-aws-terraform/actions/runs/50206759511) | Added VPC and S3 read permissions to the planning role. A live retest is still pending. |
