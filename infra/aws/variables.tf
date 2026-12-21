variable "aws_region" { type = string }
variable "allowed_cidr" { type = string }
variable "owner" { type = string }
variable "expiry" { type = string }
variable "environment" {
  type    = string
  default = "Lab"
}
variable "container_image" {
  type        = string
  description = "The existing image URI already pushed by the learner"
}
variable "app_port" {
  type    = number
  default = 8080
}
variable "desired_count" {
  type    = number
  default = 2
}
