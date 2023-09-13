variable "region" {
  default = "ap-northeast-1"
}

variable "profile" {
  default = "CHURA_DATA"
}

variable "instance_ami_id" {
  type    = string
  default = "ami-0a21e01face015dd9"
}

variable "instance_type_bastion" {
  type    = string
  default = "t2.micro"
}

variable "instance_type_core" {
  type    = string
  default = "t2.medium"
}

variable "instance_volume_size_core" {
  type    = number
  default = 20
}

variable "instance_key_name" {
  type    = string
  default = "intern-team-a"
}

variable "vpc_id_churastore" {
  type    = string
  default = "vpc-047b086f160019bb5"
}

variable "vpc_id_churawarehouse" {
  type    = string
  default = "vpc-0de1d44e4ad2b2b5d"
}

variable "main_cidr_block" {
  type    = string
  default = "10.5.0.0/16"
}
variable "cidr_block_churastore" {
  type    = string
  default = "10.0.0.0/16"
}

variable "cidr_block_churawarehouse" {
  type    = string
  default = "10.1.0.0/16"
}

