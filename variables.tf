variable "region" {
  description = "AWS region"
  default     = "us-east-2"
}

variable "instance_type" {
  description = "EC2 instance type"
  default     = "t3.micro"
}

variable "ami_id" {
  description = "AMI ID"
  default     = "ami-0b0b78dcacbab728f"
}

variable "alb_name" {
  description = "Load balancer name"
  default     = "my-alb"
}

variable "target_group_name" {
  description = "Target group name"
  default     = "my-tg"
}
