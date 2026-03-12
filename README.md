# Dataforest Infrastructure

Terraform + Docker Compose infrastructure for deploying a web application (React + Django + PostgreSQL) on AWS.

## Architecture

```
User → CloudFront (HTTPS/ACM) → EC2 (t3.small)
                                   ├── Nginx (reverse proxy, :80)
                                   │     ├── /api/*    → Django (:8000)
                                   │     ├── /admin/*  → Django (:8000)
                                   │     └── /*        → React (:3000)
                                   └── Docker Compose
                                         ├── nginx
                                         ├── frontend (React)
                                         └── backend (Django)

EC2 → RDS PostgreSQL (private subnet)
```

## Project Structure

```
├── terraform/
│   ├── vpc/              # VPC, subnets, NAT Gateway
│   ├── ec2/              # EC2 instance, security group, user data
│   ├── rds/              # RDS PostgreSQL, security group
│   └── cloudfront/       # CloudFront distribution, ACM certificate, Route53
├── docker/
│   ├── docker-compose.yml
│   ├── nginx/nginx.conf
│   ├── frontend/Dockerfile
│   └── backend/Dockerfile
```

## Prerequisites

- Terraform >= 1.5
- AWS CLI configured
- S3 bucket `dataforest-terraform-state` and DynamoDB table `terraform-lock` for remote state
- SSH key pair created in AWS
- Route53 hosted zone for domain

## AWS Services Used

| Service | Purpose |
|---------|---------|
| VPC | Network isolation (public + private subnets) |
| EC2 | Application server (Docker host) |
| RDS | Managed PostgreSQL database |
| CloudFront | CDN, SSL termination, caching |
| ACM | SSL/TLS certificate |
| Route53 | DNS management |

## Terraform Remote State

Each component stores its state separately in S3 and shares data via `terraform_remote_state`:

```
vpc/terraform.tfstate        → ec2, rds (vpc_id, subnet_ids)
ec2/terraform.tfstate        → rds, cloudfront (security_group_id, public_ip)
rds/terraform.tfstate        → (consumed by app via env vars)
cloudfront/terraform.tfstate → (final output: app URL)
```
