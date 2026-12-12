# ===============================================================================
# VPC Endpoint (Amazon ECR - Docker)
# ===============================================================================
resource "aws_vpc_endpoint" "ecr_docker" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${local.region}.ecr.dkr"
  service_region      = local.region
  vpc_endpoint_type   = "Interface"
  ip_address_type     = "ipv4"
  private_dns_enabled = true

  security_group_ids = [
    aws_security_group.vpce_ecr.id,
  ]

  subnet_ids = [
    for subnet in aws_subnet.main_private :
    subnet.id
  ]

  dns_options {
    dns_record_ip_type = "ipv4"
  }

  tags = {
    Name = "${local.project}-${local.env}-vpce-ecr-dkr"
  }
}

resource "aws_vpc_endpoint_policy" "ecr_docker" {
  vpc_endpoint_id = aws_vpc_endpoint.ecr_docker.id
  policy          = data.aws_iam_policy_document.ecr_docker.json
}

data "aws_iam_policy_document" "ecr_docker" {
  statement {
    sid    = "AllowECRDockerAccess"
    effect = "Allow"
    actions = [
      "ecr:GetAuthorizationToken",
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
    ]
    resources = [
      "*",
    ]

    principals {
      type = "AWS"
      identifiers = [
        aws_iam_role.ecs_service.arn,
        aws_iam_role.ecs_task.arn,
      ]
    }
  }
}


# ===============================================================================
# VPC Endpoint (Amazon ECR - API)
# ===============================================================================
resource "aws_vpc_endpoint" "ecr_api" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${local.region}.ecr.api"
  service_region      = local.region
  vpc_endpoint_type   = "Interface"
  ip_address_type     = "ipv4"
  private_dns_enabled = true

  security_group_ids = [
    aws_security_group.vpce_ecr.id,
  ]

  subnet_ids = [
    for subnet in aws_subnet.main_private :
    subnet.id
  ]

  dns_options {
    dns_record_ip_type = "ipv4"
  }

  tags = {
    Name = "${local.project}-${local.env}-vpce-ecr-api"
  }
}

resource "aws_vpc_endpoint_policy" "ecr_api" {
  vpc_endpoint_id = aws_vpc_endpoint.ecr_api.id
  policy          = data.aws_iam_policy_document.ecr_api.json
}

data "aws_iam_policy_document" "ecr_api" {
  statement {
    sid    = "AllowECRAPIAccess"
    effect = "Allow"
    actions = [
      "ecr:DescribeRepositories",
      "ecr:GetRepositoryPolicy",
      "ecr:ListImages",
      "ecr:DescribeImages",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchCheckLayerAvailability",
    ]
    resources = [
      "*",
    ]

    principals {
      type = "AWS"
      identifiers = [
        aws_iam_role.ecs_service.arn,
        aws_iam_role.ecs_task.arn,
      ]
    }
  }
}


# ===============================================================================
# VPC Endpoint (AWS Systems Manager)
# ===============================================================================
resource "aws_vpc_endpoint" "ssm" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${local.region}.ssm"
  service_region      = local.region
  vpc_endpoint_type   = "Interface"
  ip_address_type     = "ipv4"
  private_dns_enabled = true

  security_group_ids = [
    aws_security_group.vpce_ssm.id,
  ]

  subnet_ids = [
    for subnet in aws_subnet.main_private :
    subnet.id
  ]

  dns_options {
    dns_record_ip_type = "ipv4"
  }

  tags = {
    Name = "${local.project}-${local.env}-vpce-ssm"
  }
}

resource "aws_vpc_endpoint_policy" "ssm" {
  vpc_endpoint_id = aws_vpc_endpoint.ssm.id
  policy          = data.aws_iam_policy_document.ssm.json
}

data "aws_iam_policy_document" "ssm" {
  statement {
    sid    = "AllowSSMAccess"
    effect = "Allow"
    actions = [
      "ssm:DescribeParameters",
      "ssm:GetParameter",
      "ssm:GetParameters",
      "ssm:GetParametersByPath",
    ]
    resources = [
      "arn:aws:ssm:${local.region}:${data.aws_caller_identity.current.account_id}:parameter/${local.project}-${local.env}-*",
    ]

    principals {
      type = "AWS"
      identifiers = [
        aws_iam_role.ecs_service.arn,
        aws_iam_role.ecs_task.arn,
      ]
    }
  }
}


# ===============================================================================
# VPC Endpoint (AWS Systems Manager - Messages)
# ===============================================================================
resource "aws_vpc_endpoint" "ssm_messages" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${local.region}.ssmmessages"
  service_region      = local.region
  vpc_endpoint_type   = "Interface"
  ip_address_type     = "ipv4"
  private_dns_enabled = true

  security_group_ids = [
    aws_security_group.vpce_ssm.id,
  ]

  subnet_ids = [
    for subnet in aws_subnet.main_private :
    subnet.id
  ]

  dns_options {
    dns_record_ip_type = "ipv4"
  }

  tags = {
    Name = "${local.project}-${local.env}-vpce-ssm-messages"
  }
}

resource "aws_vpc_endpoint_policy" "ssm_messages" {
  vpc_endpoint_id = aws_vpc_endpoint.ssm_messages.id
  policy          = data.aws_iam_policy_document.ssm_messages.json
}

data "aws_iam_policy_document" "ssm_messages" {
  statement {
    sid    = "AllowSSMMessagesAccess"
    effect = "Allow"
    actions = [
      "ssmmessages:CreateControlChannel",
      "ssmmessages:CreateDataChannel",
      "ssmmessages:OpenControlChannel",
      "ssmmessages:OpenDataChannel",
    ]
    resources = [
      "*",
    ]

    principals {
      type = "AWS"
      identifiers = [
        aws_iam_role.ecs_service.arn,
        aws_iam_role.ecs_task.arn,
      ]
    }
  }
}


# ===============================================================================
# VPC Endpoint (Amazon CloudWatch Logs - Interface Endpoint)
# ===============================================================================
resource "aws_vpc_endpoint" "cloudwatch_logs" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${local.region}.logs"
  service_region      = local.region
  vpc_endpoint_type   = "Interface"
  ip_address_type     = "ipv4"
  private_dns_enabled = true

  security_group_ids = [
    aws_security_group.vpce_cloudwatch_logs.id,
  ]

  subnet_ids = [
    for subnet in aws_subnet.main_private :
    subnet.id
  ]

  dns_options {
    dns_record_ip_type = "ipv4"
  }

  tags = {
    Name = "${local.project}-${local.env}-vpce-cloudwatch-logs"
  }
}

resource "aws_vpc_endpoint_policy" "cloudwatch_logs" {
  vpc_endpoint_id = aws_vpc_endpoint.cloudwatch_logs.id
  policy          = data.aws_iam_policy_document.cloudwatch_logs.json
}

data "aws_iam_policy_document" "cloudwatch_logs" {
  statement {
    sid    = "AllowCloudWatchLogsAccess"
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]
    resources = [
      "arn:aws:logs:${local.region}:${data.aws_caller_identity.current.account_id}:log-group:/ecs/*",
      "arn:aws:logs:${local.region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/*",
      "arn:aws:logs:${local.region}:${data.aws_caller_identity.current.account_id}:log-group:${local.project}-${local.env}-*",
    ]

    principals {
      type = "AWS"
      identifiers = [
        aws_iam_role.ecs_service.arn,
        aws_iam_role.ecs_task.arn,
      ]
    }
  }
}


# ===============================================================================
# VPC Endpoint (AWS Secrets Manager - Interface Endpoint)
# ===============================================================================
resource "aws_vpc_endpoint" "secretsmanager" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${local.region}.secretsmanager"
  service_region      = local.region
  vpc_endpoint_type   = "Interface"
  ip_address_type     = "ipv4"
  private_dns_enabled = true

  security_group_ids = [
    aws_security_group.vpce_secretsmanager.id,
  ]

  subnet_ids = [
    for subnet in aws_subnet.main_private :
    subnet.id
  ]

  dns_options {
    dns_record_ip_type = "ipv4"
  }

  tags = {
    Name = "${local.project}-${local.env}-vpce-secretsmanager"
  }
}

resource "aws_vpc_endpoint_policy" "secretsmanager" {
  vpc_endpoint_id = aws_vpc_endpoint.secretsmanager.id
  policy          = data.aws_iam_policy_document.secretsmanager.json
}

data "aws_iam_policy_document" "secretsmanager" {
  statement {
    sid    = "AllowSecretsManagerAccess"
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
    ]
    resources = [
      "arn:aws:secretsmanager:${local.region}:${data.aws_caller_identity.current.account_id}:secret:${local.project}-${local.env}-*",
    ]

    principals {
      type = "AWS"
      identifiers = [
        aws_iam_role.ecs_service.arn,
        aws_iam_role.ecs_task.arn,
      ]
    }
  }
}


# ===============================================================================
# VPC Endpoint (Amazon S3 Bucket - Gateway Endpoint)
# ===============================================================================
resource "aws_vpc_endpoint" "s3_gateway" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${local.region}.s3"
  vpc_endpoint_type = "Gateway"
  ip_address_type   = "ipv4"

  route_table_ids = [
    for route_table in aws_route_table.main_private :
    route_table.id
  ]

  dns_options {
    dns_record_ip_type = "ipv4"
  }

  depends_on = [
    aws_route_table.main_private,
  ]

  tags = {
    Name = "${local.project}-${local.env}-vpce-s3"
  }
}

resource "aws_vpc_endpoint_route_table_association" "s3_gateway" {
  count           = length(local.availability_zones)
  vpc_endpoint_id = aws_vpc_endpoint.s3_gateway.id
  route_table_id  = aws_route_table.main_private[count.index].id
}

resource "aws_vpc_endpoint_policy" "s3_gateway" {
  vpc_endpoint_id = aws_vpc_endpoint.s3_gateway.id
  policy          = data.aws_iam_policy_document.s3_gateway.json
}

data "aws_iam_policy_document" "s3_gateway" {
  statement {
    sid    = "AllowS3Access"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:ListBucket",
    ]
    resources = [
      aws_s3_bucket.assets.arn,
      "${aws_s3_bucket.assets.arn}/*",
      aws_s3_bucket.uploads.arn,
      "${aws_s3_bucket.uploads.arn}/*",
      aws_s3_bucket.backup_reports.arn,
      "${aws_s3_bucket.backup_reports.arn}/*",
    ]

    principals {
      type = "AWS"
      identifiers = [
        "*",
      ]
    }
  }
}
