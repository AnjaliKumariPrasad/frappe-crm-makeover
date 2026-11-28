variable "aws_region" { 
  type = string
  default = "ap-south-1" 
}
variable "instance_id" { type = string }
variable "ec2_role_name" { type = string }
variable "alert_email" { type = string }
variable "container_name" { type = string }
