variable "region" { default = "ap-northeast-1" }
variable "cluster_name" { default = "atique-eks" }
variable "cluster_version" { default = "1.30" }
variable "name_prefix" { default = "atique" }
variable "azs" { default = ["ap-northeast-1a","ap-northeast-1c"] }
variable "private_subnets" { default = ["10.0.1.0/24","10.0.2.0/24"] }
variable "public_subnets" { default = ["10.0.3.0/24","10.0.4.0/24"] }
variable "tags" { default = { Environment = "production", Project = "eks-production" } }
