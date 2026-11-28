# Frappe CRM CloudWatch Monitoring

Monitor EC2 and Docker containers using Terraform and AWS CloudWatch.

## Features

- CPU Alarm (>80%)
- Memory Alarm (>85%)
- Docker Container Stopped Alarm
- EC2 Health Alarm
- CloudWatch Dashboard
- SNS Email Alerts

## Setup

**1. Configure Terraform**

Update `terraform.tfvars` with your AWS details.

**2. Deploy**

```bash
terraform init
terraform plan
terraform apply
```

**3. Enable Monitoring**

Install the CloudWatch Agent and configure `monitor.sh` on EC2.

**4. Verify**

AWS Console → CloudWatch → Dashboards → `Frappe-CRM-Monitoring`

Check CloudWatch Alarms and confirm the SNS email subscription.

## Cleanup

```bash
terraform destroy
``
