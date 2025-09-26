variable "vpc_id" {
  description = "Existing VPC ID"
  type        = string
}

variable "subnet1_id" {
  description = "Subnet ID for AZ1"
  type        = string
}

variable "subnet2_id" {
  description = "Subnet ID for AZ2"
  type        = string
}

variable "ami_id_1" {
  description = "AMI ID for EC2"
  type        = string
  default     = "ami-0261755bbcb8c4a84" # Amazon Linux 2 (update as per region)
}

variable "ami_id_2" {
  description = "AMI ID for EC2"
  type        = string
  default     = "ami-0261755bbcb8c4a84" # Amazon Linux 2 (update as per region)
}

variable "ami_id_3" {
  description = "AMI ID for EC2"
  type        = string
  default     = "ami-0261755bbcb8c4a84" # Amazon Linux 2 (update as per region)
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}
