resource "aws_iam_policy" "this" {
  name        = var.policy_name
  description = var.description

  policy = file(var.policy_path)
}