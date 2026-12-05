# tt – Web App on AWS (Terraform)

## Architecture

![Architecture diagram of the tt web application on AWS](architecture.png)

1. Users → Internet Gateway → ALB on HTTP :80.
2. ALB → EC2 instances in both AZs on HTTP :80; health check `GET /` must return 200.
3. Flask app → RDS PostgreSQL on TCP 5432.
4. Private-App subnets → NAT gateway in Public-A → internet (dnf / pip at first boot).
5. VPC Flow Logs → CloudWatch Logs.
6. CloudWatch alarms and EventBridge rules → SNS `tt-alerts` → e-mail.

## Goal of the project

The project uses Terraform to deploy a proof-of-concept three-tier web application on AWS (region us-east-1). The aim is to show a layout that is secure, scalable and spread over two Availability Zones, built and rebuilt entirely from code.

- **Web tier:** an internet-facing Application Load Balancer is the only public entry point.
- **App tier:** a Flask "Products Page" runs on an Auto Scaling group of EC2 instances in private subnets.
- **Data tier:** an RDS PostgreSQL database sits in isolated subnets with no internet route.
- **Security and monitoring layer:** CloudTrail, VPC Flow Logs, GuardDuty, Inspector, AWS Config and Security Hub watch the account, and alerts go to e-mail through SNS.

## Project files

| File | What's there |
| --- | --- |
| `providers.tf` | Requires Terraform ≥ 1.0 and the AWS provider `~> 6.0`, and sets the region to us-east-1. |
| `networking.tf` | The VPC (10.0.0.0/16), six subnets across us-east-1a/1b (public, private-app, private-db), the Internet Gateway, one NAT gateway with its Elastic IP, the public and private route tables with their associations, and the DB subnet group. |
| `security.tf` | The three security groups that chain internet → ALB (TCP 80) → EC2 (TCP 80) → RDS (TCP 5432). |
| `alb.tf` | The internet-facing load balancer `tt-alb` in both public subnets, target group `web-tg` with its health check on `/`, and the HTTP :80 listener that forwards to it. |
| `compute.tf` | Launch template `web-template` (t3.micro, AMI, `web-sg`) whose user data installs Python and starts the Flask Products page that creates, seeds and reads the `products` table. |
| `asg.tf` | Auto Scaling group `web-asg` (2–4 instances in the private-app subnets, registered in `web-tg`, ELB health checks) and a target-tracking policy holding average CPU at 50 %. |
| `database.tf` | RDS PostgreSQL 17 instance `products-db` (db.t3.micro, 20 GB, encrypted, not public) in the DB subnet group behind `db-sg`. |
| `cloudwatch.tf` | SNS topic `tt-alerts` with its e-mail subscription, and the four CloudWatch alarms (EC2 CPU, RDS CPU, unhealthy hosts, ALB 5XX) that notify it. |
| `eventbridge.tf` | Three EventBridge rules (GuardDuty severity ≥ 7, Inspector HIGH/CRITICAL, Config NON_COMPLIANT), each sending to the SNS topic. |
| `flowlogs.tf` | VPC Flow Logs for all traffic into CloudWatch log group `/aws/vpc/flowlogs` (30-day retention), with the IAM role and policy that allow it. |
| `iam.tf` | The AWS Config IAM role (`AWS_ConfigRole`) and the S3 bucket policies that let CloudTrail and Config write to their log buckets. |
| `security_audit.tf` | The audit services: CloudTrail with its S3 bucket, GuardDuty, AWS Config (bucket, recorder, delivery channel, recorder status, `restricted-ssh` rule), Inspector v2 for EC2, and Security Hub. |
| `outputs.tf` | Outputs `alb_dns_name`, the address to open the app in a browser. |
