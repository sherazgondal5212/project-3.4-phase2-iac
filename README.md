Project 3.4: Production-Style Web Tier on AWS with Terraform

A load-balanced, auto-scaling web tier built entirely as modular Terraform code

Show Image Show Image Show Image Show Image Show Image

</div>
1. Hero Visuals

Two nginx servers in two Availability Zones behind an Application Load Balancer, deployed from Terraform, tested end to end and fully destroyed afterwards.

Internet  -->  Application Load Balancer  -->  EC2 (AZ 1)
                                           -->  EC2 (AZ 2)
17	2	2	0
resources as code	Availability Zones	healthy instances	SSH ports open
2. Architecture Diagram
VPC 10.0.0.0/16
Internet
Application Load Balancer
EC2 t3.micro - Subnet 1 -AZ 1
EC2 t3.micro - Subnet 2 -AZ 2
S3 remote state
Terraform
Module	What it builds
modules/network	VPC, Internet Gateway, 2 public subnets (2 AZs), public route table
modules/app	ALB, target group, listener, launch template, Auto Scaling Group, security groups, IAM role for SSM
Remote state	S3 bucket with versioning, AES256 encryption, public access blocked, native state locking

Security design: Internet to ALB on port 80, and the instances accept port 80 from the ALB's security group only. There is no SSH. Instances are managed through SSM, and IMDSv2 is required.

3. Terminal Screenshots

Output copied from the AWS CloudShell session. Add real screenshots to the evidence/ folder and link them here if you want image proof as well.

Remote state bucket

text
$ aws s3api get-bucket-versioning --bucket gda-tfstate-734702670621-us-east-1
{ "Status": "Enabled" }
$ aws s3api get-public-access-block --bucket gda-tfstate-734702670621-us-east-1
{ "BlockPublicAcls": true, "IgnorePublicAcls": true,
  "BlockPublicPolicy": true, "RestrictPublicBuckets": true }

Validate and plan

text
dev $ terraform validate
Success! The configuration is valid.
dev $ terraform plan -out=tfplan
Plan: 17 to add, 0 to change, 0 to destroy.

Auto Scaling Group health

text
+----------------------+----------+-------------+
|  i-04470379421fdc8bd |  Healthy |  InService  |
|  i-0f74d057875b61390 |  Healthy |  InService  |
+----------------------+----------+-------------+

Load balancing test

text
dev $ for i in 1 2 3 4 5 6; do curl -s $URL; echo; done
<h1>Gondal Digital Agency - Project 3.4</h1><p>Served by i-04470379421fdc8bd</p>
<h1>Gondal Digital Agency - Project 3.4</h1><p>Served by i-04470379421fdc8bd</p>
<h1>Gondal Digital Agency - Project 3.4</h1><p>Served by i-0f74d057875b61390</p>
<h1>Gondal Digital Agency - Project 3.4</h1><p>Served by i-0f74d057875b61390</p>
<h1>Gondal Digital Agency - Project 3.4</h1><p>Served by i-04470379421fdc8bd</p>
<h1>Gondal Digital Agency - Project 3.4</h1><p>Served by i-04470379421fdc8bd</p>

Teardown

text
dev $ terraform destroy -auto-approve
Destroy complete! Resources: 17 destroyed.
4. Technical Workflow
Install Terraform 1.10.5 in AWS CloudShell, in the home folder so it persists between sessions.
Create the remote state bucket with versioning, AES256 encryption and public access blocked.
Configure the S3 backend with use_lockfile = true for native state locking (no DynamoDB table needed).
Write the modules: network and app, called from one root environment (environments/dev).
Validate, plan and apply: validate passed, plan showed 17 resources, apply created them.
Test and record evidence: target health first, then repeated requests through the load balancer.
Destroy and check for leftovers: 17 resources destroyed, then a check for load balancers, running instances and custom VPCs.
5. Testing & Evidence
Check	Result
terraform validate	Configuration is valid
terraform plan	17 to add, 0 to change, 0 to destroy
Auto Scaling Group health	2 of 2 instances Healthy / InService
Load balancing	6 requests served by 2 different instance IDs
terraform destroy	17 resources destroyed
Post-destroy cleanup check	No load balancers, no running instances, no custom VPCs

Test notes are also kept in evidence/test-results.md.

6. Automation Scripts Breakdown

Backend: remote state with native locking (environments/dev/backend.tf)

hcl
backend "s3" {
  bucket       = "gda-tfstate-734702670621-us-east-1"
  key          = "project-3.4/dev/terraform.tfstate"
  region       = "us-east-1"
  encrypt      = true
  use_lockfile = true
}

Network module: subnets across two AZs (modules/network/main.tf)

hcl
resource "aws_subnet" "public" {
  count             = 2
  vpc_id            = aws_vpc.this.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone = data.aws_availability_zones.az.names[count.index]
}

App module: instance security group chained to the ALB (modules/app/main.tf)

hcl
ingress {
  from_port       = 80
  to_port         = 80
  protocol        = "tcp"
  security_groups = [aws_security_group.alb.id]
}

Launch template: IMDSv2 and nginx bootstrap (modules/app/main.tf)

hcl
metadata_options {
  http_tokens   = "required"   # IMDSv2 only
  http_endpoint = "enabled"
}

The user_data script installs nginx, writes the instance ID into index.html and enables the service. That page is what the load-balancing test reads.

7. Project Outcomes & Metrics
Area	Outcome
Measured	17 resources created and destroyed from code, 2 of 2 instances healthy, 2 distinct servers answering through one URL
Security	No SSH, SSM access, IMDSv2 required, instances reachable only through the ALB, encrypted and versioned private state
Cost handling	No NAT Gateway, no database, t3.micro instances, destroyed right after testing, all resources tagged for cleanup

Known limitations

HTTP only, no HTTPS certificate
Instances sit in public subnets to avoid NAT cost; a production design would use private subnets with NAT or VPC endpoints
No database tier, CloudWatch alarms or scaling policies yet
This is a new design built to an infrastructure-as-code pattern, not a copy of an earlier deployment
8. GitHub & Live Links
Repository: github.com/sherazgondal5212/project-3.4-phase2-iac
Case-study page: docs/index.html in this repository
GitHub profile: github.com/sherazgondal5212
Live URL: none. The environment was destroyed after testing to avoid AWS charges.

Run it yourself

bash
cd environments/dev
terraform init
terraform plan -out=tfplan
terraform apply tfplan
# test, then clean up
terraform destroy

The ALB and two instances cost roughly $0.05 per hour while running, so destroy when you finish.

9. Gondal Digital Agency Branding
<div align="center">

Gondal Digital Agency

Premium international cloud and digital engineering. A reliable technology partner for international startups and businesses.

Built by Muhammad Sheraz Gondal, Founder & CEO

gondaldigitalagency.com

</div>
