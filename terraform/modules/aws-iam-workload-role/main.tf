locals {
  common_tags = merge(
    {
      Environment = var.environment
      ManagedBy   = "Terraform"
      Module      = "aws-iam-workload-role"
    },
    var.tags
  )

  s3_object_arns = [for arn in var.allowed_s3_bucket_arns : "${arn}/*"]
}

data "aws_iam_policy_document" "irsa_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_provider_url}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_provider_url}:sub"
      values   = ["system:serviceaccount:${var.kubernetes_namespace}:${var.kubernetes_service_account}"]
    }
  }
}

resource "aws_iam_role" "this" {
  name                 = var.role_name
  assume_role_policy   = data.aws_iam_policy_document.irsa_trust.json
  permissions_boundary = var.permissions_boundary_arn
  max_session_duration = var.max_session_duration
  tags                 = local.common_tags
}

data "aws_iam_policy_document" "s3_scoped_access" {
  count = length(var.allowed_s3_bucket_arns) > 0 ? 1 : 0

  statement {
    sid    = "AllowScopedBucketListing"
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation",
    ]
    resources = var.allowed_s3_bucket_arns
  }

  statement {
    sid    = "AllowScopedObjectReadWrite"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
    ]
    resources = local.s3_object_arns
  }
}

resource "aws_iam_role_policy" "s3_scoped_access" {
  count = length(var.allowed_s3_bucket_arns) > 0 ? 1 : 0

  name   = "${var.role_name}-s3-scoped"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.s3_scoped_access[0].json
}
