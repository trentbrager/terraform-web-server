variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "instance1_name" {
  description = "Name tag for the first web server"
  type        = string
}

variable "instance2_name" {
  description = "Name tag for the second web server"
  type        = string
}
