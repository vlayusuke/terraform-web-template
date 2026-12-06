# ===============================================================================
# Amazon EFS File System
# ===============================================================================
resource "aws_efs_file_system" "main" {
  region           = local.region
  creation_token   = "${local.project}-${local.env}-efs"
  encrypted        = true
  kms_key_id       = aws_kms_key.efs.arn
  performance_mode = "generalPurpose"
  throughput_mode  = "bursting"

  lifecycle_policy {
    transition_to_ia = "AFTER_365_DAYS"
  }

  protection {
    replication_overwrite = "ENABLED"
  }

  depends_on = [
    aws_kms_key.efs,
  ]

  tags = {
    Name = "${local.project}-${local.env}-efs"
  }
}

resource "aws_efs_file_system_policy" "main" {
  region         = local.region
  file_system_id = aws_efs_file_system.main.id
  policy         = data.aws_iam_policy_document.efs_filesystem_policy.json
}

data "aws_iam_policy_document" "efs_filesystem_policy" {
  statement {
    sid    = "SecureEFSAccess"
    effect = "Allow"
    actions = [
      "elasticfilesystem:ClientMount",
      "elasticfilesystem:ClientWrite",
      "elasticfilesystem:ClientRootAccess",
      "elasticfilesystem:ListTagsForResource",
    ]
    resources = [
      aws_efs_file_system.main.arn,
    ]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values = [
        "true",
      ]
    }
  }
}

resource "aws_efs_access_point" "main" {
  region         = local.region
  file_system_id = aws_efs_file_system.main.id

  tags = {
    Name = "${local.project}-${local.env}-efs-access-point"
  }
}

resource "aws_efs_mount_target" "main_a" {
  region          = local.region
  file_system_id  = aws_efs_file_system.main.id
  subnet_id       = aws_subnet.main_private[0].id
  ip_address_type = "IPV4_ONLY"

  security_groups = [
    aws_security_group.efs.id,
  ]

  lifecycle {
    ignore_changes = [
      security_groups,
    ]
  }
}

resource "aws_efs_mount_target" "main_c" {
  region          = local.region
  file_system_id  = aws_efs_file_system.main.id
  subnet_id       = aws_subnet.main_private[1].id
  ip_address_type = "IPV4_ONLY"

  security_groups = [
    aws_security_group.efs.id,
  ]

  lifecycle {
    ignore_changes = [
      security_groups,
    ]
  }
}
