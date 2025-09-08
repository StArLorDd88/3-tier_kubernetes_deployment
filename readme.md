## 3-Tier E-Commerce Infrastructure (Terraform + AWS)
# This project provisions a secure, highly available infrastructure on AWS using Terraform.

1. Frontend → React app hosted in S3 + CloudFront
2. Backend → Node.js server on EC2 in private subnet, exposed via ALB
3. Networking → VPC, subnets, IGW, NAT, route tables, security groups

## Architecture Overview

# VPC & Networking
* VPC → 10.0.0.0/16
* Public Subnets → For ALB, NAT Gateway
* Private Subnets → For backend EC2 instances
* Internet Gateway → Internet access for public subnets
* NAT Gateway → Outbound-only internet for private subnets

# Routing:
Public subnets route → Internet Gateway
Private subnets route → NAT Gateway

## Backend (EC2 + ALB)
# EC2 (private subnet):
* Runs Node.js backend app
* Bootstrapped with user_data (installs Node, Git, clones repo, starts server)
* No public IP → fully isolated

# Application Load Balancer (ALB):
* Lives in public subnets
* Receives HTTP traffic
* Forwards requests to backend EC2 via target group

# Security:
* ALB accepts traffic only from CloudFront CIDRs
* Backend accepts traffic only from ALB

## Frontend (React + S3 + CloudFront)
# S3 Bucket:
* Hosts React build files
* Website hosting enabled (index.html for both index and error)
* Public access blocked

CloudFront Distribution:
* S3 bucket as origin
* Secured with Origin Access Identity (OAI)
* HTTPS enforced
* SPA fallback → index.html
* Caches static assets globally

## Combined Request Flow
* User opens https://<cloudfront-domain>.cloudfront.net
* CloudFront serves cached React build from S3
* React app loads in browser
* Backend API Calls
* React app calls /api/* endpoints
* Request flows → CloudFront (future setup for routing) → ALB → EC2 backend

## Best Practices Implemented
* S3 bucket private, only CloudFront OAI can access
* ALB locked to CloudFront IP ranges
* Backend EC2 lives in private subnet (no direct internet exposure)
* Outbound access via NAT Gateway for updates & dependencies
* Terraform uses AWS managed policies for cache/origin request
* SPA fallback with index.html for React Router