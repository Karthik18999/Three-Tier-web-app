# AWS Three-Tier Web Application with Terraform

A modular, production-structured **Three-Tier Web Architecture** deployed on AWS (`us-east-1`) using **Terraform Infrastructure as Code (IaC)**. This project separates the presentation, application, and data layers across multiple Availability Zones for high availability, scalability, and defense-in-depth security.

---

## Architecture Overview

```text
[ User Browser ]
       │
       ├──► Static UI ─────► [ Tier 1: Presentation ]
       │                     Amazon S3 Static Website Hosting
       │
       └──► HTTP Traffic ──► [ Tier 2: Application ]
                             Application Load Balancer (Public Subnets)
                                       │
                                       ▼
                             EC2 Auto Scaling Group (Private Subnets)
                                       │
                                       ▼
                             [ Tier 3: Data ]
                             Amazon RDS PostgreSQL (Private Subnets)
```

### Tier Breakdown
1. **Presentation Tier (`frontend_tier.tf`):** Hosts static frontend assets (`index.html`) on **Amazon S3** configured for static website hosting with public read access.
2. **Application Tier (`app_tier.tf`):** Uses an **Application Load Balancer (ALB)** in public subnets to distribute incoming HTTP traffic across an **EC2 Auto Scaling Group** (Ubuntu 22.04 + Nginx) running inside private subnets.
3. **Data Tier (`data_tier.tf`):** Runs a managed **Amazon RDS PostgreSQL** instance inside isolated private subnets with zero direct internet access.

---

## Key Features
* **Multi-AZ High Availability:** Public and private subnets span two Availability Zones (`us-east-1a` and `us-east-1b`).
* **Defense-in-Depth Security:** Chained Security Groups enforce strict least-privilege traffic flow:
  `Internet (Port 80) ──► ALB ──► EC2 App Tier (Port 80) ──► RDS PostgreSQL (Port 5432)`
* **Outbound Private Connectivity:** A **NAT Gateway** in the public subnet enables private EC2 instances to install packages and security updates without exposing them to inbound internet traffic.
* **Auto Scaling:** Automatically scales EC2 instances between `1` and `4` nodes based on desired capacity and ALB health checks.
* **Modular File Layout:** Clean separation of networking, security, compute, database, and frontend resources.

---

## Project Structure

```text
├── provider.tf         # Terraform version & AWS provider configuration
├── variables.tf        # Input variable definitions
├── terraform.tfvars    # Environment-specific values (gitignored)
├── vpc.tf              # VPC, public/private subnets, IGW, NAT Gateway, route tables
├── security.tf         # Chained security groups (ALB -> App -> DB)
├── app_tier.tf         # ALB, Target Group, Launch Template, Auto Scaling Group
├── data_tier.tf        # DB Subnet Group & private RDS PostgreSQL instance
├── frontend_tier.tf    # S3 bucket, static website config, and bucket policy
└── outputs.tf          # S3 frontend URL, ALB DNS name, and RDS endpoint
```

---

## Prerequisites
* [Terraform](https://hashicorp.com) `>= 1.5.0`
* [AWS CLI](https://amazon.com) configured with valid credentials (`aws configure`)
* Target AWS Region set to `us-east-1`

---

## Deployment Steps

### 1. Clone the Repository
```bash
git clone https://github.com/<your-username>/<your-repo-name>.git
cd <your-repo-name>
```

### 2. Create `terraform.tfvars`
Create a `terraform.tfvars` file in the root directory with your database password and a globally unique S3 bucket name:
```hcl
db_password = "StrongPassword123!"
bucket_name = "your-unique-three-tier-frontend-2026"
```
> **Note:** Add `terraform.tfvars` and `*.tfstate*` to `.gitignore` so secrets and state files are never pushed to GitHub.

### 3. Initialize & Validate
```bash
terraform init
terraform validate
```

### 4. Preview & Deploy Infrastructure
```bash
terraform plan
terraform apply -auto-approve
```

### 5. Verify Endpoints
Once deployment completes, view the provisioned endpoints:
```bash
terraform output
```
* **Frontend URL:** Open `s3_frontend_url` in your browser (after uploading an `index.html` file).
* **Backend Load Balancer:** Open `alb_backend_dns` in your browser to verify responses from the Auto Scaling Nginx instances.

---

## Clean Up (Avoid Ongoing AWS Charges)
Resources such as the **NAT Gateway**, **Application Load Balancer**, and **RDS instance** incur hourly AWS charges. Destroy the stack when finished testing:

```bash
terraform destroy -auto-approve
```

