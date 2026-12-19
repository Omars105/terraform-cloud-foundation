data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "app_instance" {
  name               = "${var.name_prefix}-app-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.app_instance.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

data "aws_iam_policy_document" "s3_read" {
  count = var.artifacts_bucket_arn != "" ? 1 : 0

  statement {
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:ListBucket",
    ]
    resources = [
      var.artifacts_bucket_arn,
      "${var.artifacts_bucket_arn}/*",
    ]
  }
}

resource "aws_iam_role_policy" "s3_read" {
  count = var.artifacts_bucket_arn != "" ? 1 : 0

  name   = "${var.name_prefix}-s3-read"
  role   = aws_iam_role.app_instance.id
  policy = data.aws_iam_policy_document.s3_read[0].json
}

resource "aws_iam_instance_profile" "app_instance" {
  name = "${var.name_prefix}-app-profile"
  role = aws_iam_role.app_instance.name
}
