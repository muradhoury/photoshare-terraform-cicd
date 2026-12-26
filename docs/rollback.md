# PhotoShare | Automatic release rollback

On December 26, 2026, a controlled release failed in the Oregon lab. AWS CodePipeline automatically selected the previous successful revision. Requests through the Application Load Balancer then returned that same version.

## Release architecture

GitHub Actions provisions the Terraform lab. A separate [CloudFormation template](../release/pipeline.yml) defines the application pipeline. The EC2 action deploys to one host at a time.

```mermaid
flowchart LR
  G[GitHub via CodeConnections] --> B[CodeBuild tests and packaging]
  B --> S[S3 release bundle]
  S --> E[CodePipeline EC2 action]
  E --> V{AfterDeploy verification}
  V -->|Failure| R[Rollback to successful bundle]
  R --> E
  V -->|Success| H[CloudWatch alarm checks]
  H -->|Alarm| R
```

## What happened

| Run | Revision | Result |
| --- | --- | --- |
| Baseline | [60028c3](https://github.com/muradhoury/photoshare-terraform-cicd/commit/60028c312213cc1ad898e0feba4e3e7885afd01a) | Both EC2 targets reported success |
| Controlled failure | [e517d26](https://github.com/muradhoury/photoshare-terraform-cicd/commit/e517d26adc0fe3128117d5e4f0e930cf7ace1e34) | Source and build passed. Release failed |
| Automated rollback | `60028c3` | CodePipeline reported success |

The drill used a one-time source override from `test/automatic-rollback`. The marker stayed off `main`. When [package.sh](../release/package.sh) finds `release/drill.fail`, it replaces the bundle's verification script with one that exits with status 1. The [deployment specification](../release/deployspec.yml) runs it after installation. This exercises release failure separately from unit tests.

![CodePipeline history showing the original success, failed test and successful automated rollback](../screenshots/rollback.png)

## Live verification

After recovery, both `/version.txt` and the homepage returned `60028c312213cc1ad898e0feba4e3e7885afd01a` through the load balancer. The browser rendered all three illustrations. These checks confirm the version served through the load balancer. They do not establish uninterrupted availability or independently verify every host.

![PhotoShare gallery displaying the restored revision and three illustrations](../screenshots/gallery.png)

## Cleanup

Verify no release is active. Record the artifact bucket name and remove the application stack before destroying Terraform resources. Check the retained artifact bucket separately. Preserve the Terraform state bucket. Back up any required data before using the [lab teardown workflow](setup.md#4-remove-the-lab).
