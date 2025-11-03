variable "aws_region"{
    description = "AWS region"
    type = string
    default = "us-east-1"
}

variable "instance_type" {
  description = "Type d'instance EC2"
  type = string
  default = "t3.micro"
}

variable "instance_count" {
  description = "number"
  default = 3
}