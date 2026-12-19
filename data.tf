data "aws_ssm_parameter" "vpc_id" {
  name = "/${var.environment}/network/vpc-id"
}

data "aws_ssm_parameter" "private_subnets" {
  name = "/${var.environment}/network/private-subnet-ids"
}

data "aws_ssm_parameter" "jenkins_role_arn" {
  name = "/${var.environment}/jenkins/role-arn"
}

locals {
  vpc_id          = data.aws_ssm_parameter.vpc_id.value
  private_subnets = split(",", data.aws_ssm_parameter.private_subnets.value)
  jenkins_role_arn = data.aws_ssm_parameter.jenkins_role_arn.value
}