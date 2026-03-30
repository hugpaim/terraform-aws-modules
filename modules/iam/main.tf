cat > modules/iam/main.tf << 'EOF'
locals {
  tags = merge(var.tags, {
    Module    = "iam"
    ManagedBy = "terraform"
  })
}

data "aws_iam_policy_document" "assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = var.role_name
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  tags               = merge(local.tags, { Name = var.role_name })
}

data "aws_iam_policy_document" "s3" {
  count = length(var.s3_buckets) > 0 ? 1 : 0
  statement {
    sid     = "S3BucketAccess"
    effect  = "Allow"
    actions = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket"]
    resources = flatten([
      var.s3_buckets,
      [for b in var.s3_buckets : "${b}/*"]
    ])
  }
}

resource "aws_iam_policy" "s3" {
  count  = length(var.s3_buckets) > 0 ? 1 : 0
  name   = "${var.role_name}-s3-policy"
  policy = data.aws_iam_policy_document.s3[0].json
  tags   = local.tags
}

resource "aws_iam_role_policy_attachment" "s3" {
  count      = length(var.s3_buckets) > 0 ? 1 : 0
  role       = aws_iam_role.this.name
  policy_arn = aws_iam_policy.s3[0].arn
}

resource "aws_iam_role_policy_attachment" "extra" {
  for_each   = toset(var.managed_policy_arns)
  role       = aws_iam_role.this.name
  policy_arn = each.value
}

resource "aws_iam_instance_profile" "this" {
  name = "${var.role_name}-profile"
  role = aws_iam_role.this.name
  tags = local.tags
}
EOF
