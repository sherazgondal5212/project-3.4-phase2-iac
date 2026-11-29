# Project 3.4: Production-Style Web Tier on AWS with Terraform

Infrastructure as Code project by Gondal Digital Agency. A load-balanced, auto-scaling web tier built with modular Terraform and remote state.

## Architecture

Internet -> Application Load Balancer -> Auto Scaling Group (2x t3.micro, Amazon Linux 2023, nginx) across 2 Availability Zones.

- **network module:** VPC 10.0.0.0/16, 2 public subnets (2 AZs), Internet Gateway, route table
- **app module:** ALB, target group, launch template, ASG, security groups, IAM role
- **Remote state:** S3 bucket with versioning, AES256 encryption, public access blocked, S3-native locking (Terraform >= 1.10)

## Security decisions

- Security groups are chained: Internet -> ALB (port 80) -> instances (port 80 from ALB only)
- No SSH. Instance access is via SSM (AmazonSSMManagedInstanceCore role)
- IMDSv2 enforced on instances
- All resources tagged via provider default_tags

## Verified evidence

See `evidence/test-results.md`:
- terraform validate passed, plan showed 17 resources
- Both ASG instances Healthy / InService
- 6 requests through the ALB were served by two different instance IDs
- terraform destroy removed all 17 resources

## Usage

    cd environments/dev
    terraform init
    terraform plan -out=tfplan
    terraform apply tfplan
    terraform destroy

## Limitations

- HTTP only (no HTTPS/ACM certificate)
- Instances sit in public subnets to avoid NAT Gateway cost; a production setup would use private subnets with NAT or VPC endpoints
- No database tier, no CloudWatch alarms or scaling policies
- Not a reconstruction of an earlier Phase 2 deployment; it is a new design built to the same IaC pattern
