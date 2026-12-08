# ===============================================================================
# AWS KMS Key for Application
# ===============================================================================
resource "aws_kms_key" "application" {
  description             = "${local.project}-${local.env}-kms-application-key"
  enable_key_rotation     = true
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 7

  tags = {
    Name = "${local.project}-${local.env}-kms-application-key"
  }
}


# ===============================================================================
# AWS KMS Key Policy for Application
# ===============================================================================
resource "aws_kms_key_policy" "application" {
  key_id = aws_kms_key.application.key_id
  policy = data.aws_iam_policy_document.application_kms_policy.json
}

data "aws_iam_policy_document" "application_kms_policy" {
  statement {
    sid    = "ApplicationKMS"
    effect = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
    ]
    resources = [
      aws_kms_key.application.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "ecs.amazonaws.com",
        "ecs-tasks.amazonaws.com",
        "ec2.amazonaws.com",
        "secretsmanager.amazonaws.com",
      ]
    }
  }

  statement {
    sid    = "AllowAccountAccess"
    effect = "Allow"
    actions = [
      "kms:*",
    ]
    resources = [
      aws_kms_key.application.arn,
    ]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }
  }
}


# ===============================================================================
# AWS KMS Key for Amazon ECR
# ===============================================================================
resource "aws_kms_key" "ecr" {
  description             = "${local.project}-${local.env}-kms-ecr-key"
  enable_key_rotation     = true
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 7

  tags = {
    Name = "${local.project}-${local.env}-kms-ecr-key"
  }
}


# ===============================================================================
# AWS KMS Key Policy for Amazon ECR
# ===============================================================================
resource "aws_kms_key_policy" "ecr" {
  key_id = aws_kms_key.ecr.key_id
  policy = data.aws_iam_policy_document.ecr_kms_policy.json
}

data "aws_iam_policy_document" "ecr_kms_policy" {
  statement {
    sid    = "ECRKMS"
    effect = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
    ]
    resources = [
      aws_kms_key.ecr.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "ecr.amazonaws.com",
      ]
    }
  }

  statement {
    sid    = "AllowAccountAccess"
    effect = "Allow"
    actions = [
      "kms:*",
    ]
    resources = [
      aws_kms_key.ecr.arn,
    ]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }
  }
}


# ===============================================================================
# AWS KMS Key for AWS Lambda
# ===============================================================================
resource "aws_kms_key" "lambda" {
  description             = "${local.project}-${local.env}-kms-lmd-key"
  enable_key_rotation     = true
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 7

  tags = {
    Name = "${local.project}-${local.env}-kms-lmd-key"
  }
}


# ===============================================================================
# AWS KMS Key Policy for AWS Lambda
# ===============================================================================
resource "aws_kms_key_policy" "lambda" {
  key_id = aws_kms_key.lambda.key_id
  policy = data.aws_iam_policy_document.lambda_kms_policy.json
}

data "aws_iam_policy_document" "lambda_kms_policy" {
  statement {
    sid    = "LambdaKMS"
    effect = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
    ]
    resources = [
      aws_kms_key.lambda.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "lambda.amazonaws.com",
      ]
    }
  }

  statement {
    sid    = "AllowAccountAccess"
    effect = "Allow"
    actions = [
      "kms:*",
    ]
    resources = [
      aws_kms_key.lambda.arn,
    ]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }
  }
}


# ===============================================================================
# AWS KMS Key for Amazon Aurora
# ===============================================================================
resource "aws_kms_key" "aurora" {
  description             = "${local.project}-${local.env}-kms-aur-key"
  enable_key_rotation     = true
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 7

  tags = {
    Name = "${local.project}-${local.env}-kms-aur-key"
  }
}


# ===============================================================================
# AWS KMS Key Policy for Amazon Aurora
# ===============================================================================
resource "aws_kms_key_policy" "aurora" {
  key_id = aws_kms_key.aurora.key_id
  policy = data.aws_iam_policy_document.aurora_kms_policy.json
}

data "aws_iam_policy_document" "aurora_kms_policy" {
  statement {
    sid    = "AuroraKMS"
    effect = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
    ]
    resources = [
      aws_kms_key.aurora.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "rds.amazonaws.com",
      ]
    }
  }

  statement {
    sid    = "AllowAccountAccess"
    effect = "Allow"
    actions = [
      "kms:*",
    ]
    resources = [
      aws_kms_key.aurora.arn,
    ]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }
  }
}


# ===============================================================================
# AWS KMS Key for Amazon Aurora (ap-northeast-3)
# ===============================================================================
resource "aws_kms_key" "aurora_osaka" {
  provider                = aws.osaka
  description             = "${local.project}-${local.env}-kms-aur-key-osaka"
  enable_key_rotation     = true
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 7

  tags = {
    Name = "${local.project}-${local.env}-kms-aur-key-osaka"
  }
}


# ===============================================================================
# AWS KMS Key Policy for Amazon Aurora (ap-northeast-3)
# ===============================================================================
resource "aws_kms_key_policy" "aurora_osaka" {
  provider = aws.osaka
  key_id   = aws_kms_key.aurora_osaka.key_id
  policy   = data.aws_iam_policy_document.aurora_osaka_kms_policy.json
}

data "aws_iam_policy_document" "aurora_osaka_kms_policy" {
  statement {
    sid    = "AuroraKMS"
    effect = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
    ]
    resources = [
      aws_kms_key.aurora_osaka.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "rds.amazonaws.com",
      ]
    }
  }

  statement {
    sid    = "AllowAccountAccess"
    effect = "Allow"
    actions = [
      "kms:*",
    ]
    resources = [
      aws_kms_key.aurora_osaka.arn,
    ]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }
  }
}


# ===============================================================================
# AWS KMS Key for Amazon ElastiCache
# ===============================================================================
resource "aws_kms_key" "elasticache" {
  description             = "${local.project}-${local.env}-kms-elc-key"
  enable_key_rotation     = true
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 7

  tags = {
    Name = "${local.project}-${local.env}-kms-elc-key"
  }
}


# ===============================================================================
# AWS KMS Key Policy for Amazon ElastiCache
# ===============================================================================
resource "aws_kms_key_policy" "elasticache" {
  key_id = aws_kms_key.elasticache.key_id
  policy = data.aws_iam_policy_document.elasticache_kms_policy.json
}

data "aws_iam_policy_document" "elasticache_kms_policy" {
  statement {
    sid    = "ElasticacheKMS"
    effect = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
    ]
    resources = [
      aws_kms_key.elasticache.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "elasticache.amazonaws.com",
      ]
    }
  }

  statement {
    sid    = "SecretsManagerKMS"
    effect = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
    ]
    resources = [
      aws_kms_key.elasticache.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "secretsmanager.amazonaws.com",
      ]
    }
  }

  statement {
    sid    = "AllowAccountAccess"
    effect = "Allow"
    actions = [
      "kms:*",
    ]
    resources = [
      aws_kms_key.elasticache.arn,
    ]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }
  }
}


# ===============================================================================
# AWS KMS Key for Amazon EFS
# ===============================================================================
resource "aws_kms_key" "efs" {
  description             = "${local.project}-${local.env}-kms-efs-key"
  enable_key_rotation     = true
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 7

  tags = {
    Name = "${local.project}-${local.env}-kms-efs-key"
  }
}


# ===============================================================================
# AWS KMS Key Policy for Amazon EFS
# ===============================================================================
resource "aws_kms_key_policy" "efs" {
  key_id = aws_kms_key.efs.key_id
  policy = data.aws_iam_policy_document.efs_kms_policy.json
}

data "aws_iam_policy_document" "efs_kms_policy" {
  statement {
    sid    = "EFSKMS"
    effect = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:CreateGrant",
      "kms:DescribeKey",
    ]
    resources = [
      "*",
    ]

    principals {
      type = "AWS"
      identifiers = [
        "*",
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values = [
        "elasticfilesystem.${local.region}.amazonaws.com",
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "kms:CallerAccount"
      values = [
        data.aws_caller_identity.current.account_id,
      ]
    }
  }

  statement {
    sid    = "AllowAccountAccess"
    effect = "Allow"
    actions = [
      "kms:*",
    ]
    resources = [
      aws_kms_key.efs.arn,
    ]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }
  }
}


# ===============================================================================
# AWS KMS Key for Amazon EBS
# ===============================================================================
resource "aws_kms_key" "ebs" {
  description             = "${local.project}-${local.env}-kms-ebs-key"
  enable_key_rotation     = true
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 7

  tags = {
    Name = "${local.project}-${local.env}-kms-ebs-key"
  }
}


# ===============================================================================
# AWS KMS Key Policy for Amazon EBS
# ===============================================================================
resource "aws_kms_key_policy" "ebs" {
  key_id = aws_kms_key.ebs.key_id
  policy = data.aws_iam_policy_document.ebs_kms_policy.json
}

data "aws_iam_policy_document" "ebs_kms_policy" {
  statement {
    sid    = "EBSKMS"
    effect = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
    ]
    resources = [
      aws_kms_key.ebs.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "ebs.amazonaws.com",
      ]
    }
  }

  statement {
    sid    = "AllowAccountAccess"
    effect = "Allow"
    actions = [
      "kms:*",
    ]
    resources = [
      aws_kms_key.ebs.arn,
    ]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }
  }
}


# ===============================================================================
# AWS KMS Key for Amazon EventBridge
# ===============================================================================
resource "aws_kms_key" "event_bridge" {
  description             = "${local.project}-${local.env}-kms-eb-key"
  enable_key_rotation     = true
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 7

  tags = {
    Name = "${local.project}-${local.env}-kms-eb-key"
  }
}


# ===============================================================================
# AWS KMS Key Policy for Amazon EventBridge
# ===============================================================================
resource "aws_kms_key_policy" "event_bridge" {
  key_id = aws_kms_key.event_bridge.key_id
  policy = data.aws_iam_policy_document.event_bridge_kms_policy.json
}

data "aws_iam_policy_document" "event_bridge_kms_policy" {
  statement {
    sid    = "EventBridgeKMS"
    effect = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
    ]
    resources = [
      aws_kms_key.event_bridge.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "events.amazonaws.com",
      ]
    }
  }

  statement {
    sid    = "AllowAccountAccess"
    effect = "Allow"
    actions = [
      "kms:*",
    ]
    resources = [
      aws_kms_key.event_bridge.arn,
    ]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }
  }
}


# ===============================================================================
# AWS KMS Key for Amazon CloudWatch Synthetics
# ===============================================================================
resource "aws_kms_key" "synthetics" {
  description             = "${local.project}-${local.env}-kms-cwt-syn-key"
  enable_key_rotation     = true
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 7

  tags = {
    Name = "${local.project}-${local.env}-kms-cwt-syn-key"
  }
}


# ===============================================================================
# AWS KMS Key Policy for Amazon CloudWatch Synthetics
# ===============================================================================
resource "aws_kms_key_policy" "synthetics" {
  key_id = aws_kms_key.synthetics.key_id
  policy = data.aws_iam_policy_document.synthetics_kms_policy.json
}

data "aws_iam_policy_document" "synthetics_kms_policy" {
  statement {
    sid    = "SyntheticsKMS"
    effect = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
    ]
    resources = [
      aws_kms_key.synthetics.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "synthetics.amazonaws.com",
      ]
    }
  }

  statement {
    sid    = "AllowAccountAccess"
    effect = "Allow"
    actions = [
      "kms:*",
    ]
    resources = [
      aws_kms_key.synthetics.arn,
    ]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }
  }
}


# ===============================================================================
# AWS KMS Key for AWS Backup Vault (ap-northeast-1)
# ===============================================================================
resource "aws_kms_key" "backup_vault" {
  description             = "${local.project}-${local.env}-kms-bak-key"
  enable_key_rotation     = true
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 7

  tags = {
    Name = "${local.project}-${local.env}-kms-bak-key"
  }
}


# ===============================================================================
# AWS KMS Key Policy for AWS Backup Vault (ap-northeast-1)
# ===============================================================================
resource "aws_kms_key_policy" "backup_vault" {
  key_id = aws_kms_key.backup_vault.key_id
  policy = data.aws_iam_policy_document.backup_vault_kms_policy.json
}

data "aws_iam_policy_document" "backup_vault_kms_policy" {
  statement {
    sid    = "AllowBackupService"
    effect = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
    ]
    resources = [
      aws_kms_key.backup_vault.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "backup.amazonaws.com",
      ]
    }
  }

  statement {
    sid    = "AllowAccountAccess"
    effect = "Allow"
    actions = [
      "kms:*",
    ]
    resources = [
      aws_kms_key.backup_vault.arn,
    ]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }
  }
}


# ===============================================================================
# AWS KMS Key for AWS Backup Vault (ap-northeast-3)
# ===============================================================================
resource "aws_kms_key" "backup_vault_osaka" {
  provider                = aws.osaka
  description             = "${local.project}-${local.env}-kms-bak-key-osaka"
  enable_key_rotation     = true
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 7

  tags = {
    Name = "${local.project}-${local.env}-kms-bak-key-osaka"
  }
}


# ===============================================================================
# AWS KMS Key Policy for AWS Backup Vault (ap-northeast-3)
# ===============================================================================
resource "aws_kms_key_policy" "backup_vault_osaka" {
  provider = aws.osaka
  key_id   = aws_kms_key.backup_vault_osaka.key_id
  policy   = data.aws_iam_policy_document.backup_vault_osaka_kms_policy.json
}

data "aws_iam_policy_document" "backup_vault_osaka_kms_policy" {
  statement {
    sid    = "AllowBackupService"
    effect = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
    ]
    resources = [
      aws_kms_key.backup_vault_osaka.arn,
    ]

    principals {
      type = "Service"
      identifiers = [
        "backup.amazonaws.com",
      ]
    }
  }

  statement {
    sid    = "AllowAccountAccess"
    effect = "Allow"
    actions = [
      "kms:*",
    ]
    resources = [
      aws_kms_key.backup_vault_osaka.arn,
    ]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }
  }
}
