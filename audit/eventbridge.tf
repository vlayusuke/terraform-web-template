# ===============================================================================
# Amazon EventBridge (AWS Config compliance check)
# ===============================================================================
resource "aws_cloudwatch_event_rule" "config_check_compliance" {
  name           = "${local.project}-${local.env}-ebd-cfg-check-compliance"
  description    = "EventBridge rule to capture AWS Config compliance check events"
  event_bus_name = "default"
  state          = "ENABLED"
  force_destroy  = true

  event_pattern = jsonencode({
    "source" : [
      "aws.config"
    ],
    "detail-type" : [
      "Config Rules Complete Change"
    ],
    "detail" : {
      "messageType" : [
        "ComplianceChangeNotification"
      ]
    }
  })

  tags = {
    Name = "${local.project}-${local.env}-ebd-cfg-check-compliance"
  }
}

resource "aws_cloudwatch_event_target" "config_check_compliance" {
  rule      = aws_cloudwatch_event_rule.config_check_compliance.name
  target_id = aws_sns_topic.event_notifications_audit.name
  arn       = aws_sns_topic.event_notifications_audit.arn
}


# ===============================================================================
# Amazon EventBridge (AWS Config capture non-compliance)
# ===============================================================================
resource "aws_cloudwatch_event_rule" "config_non_compliance" {
  name           = "${local.project}-${local.env}-ebd-cfg-non-compliance"
  description    = "EventBridge rule to capture AWS Config non-compliance events"
  event_bus_name = "default"
  state          = "ENABLED"
  force_destroy  = true

  event_pattern = jsonencode({
    "source" : [
      "aws.config"
    ],
    "detail-type" : [
      "Config Rules Compliance Change"
    ],
    "detail" : {
      "complianceType" : [
        "NON_COMPLIANT"
      ]
    }
  })

  tags = {
    Name = "${local.project}-${local.env}-ebd-cfg-non-compliance"
  }
}

resource "aws_cloudwatch_event_target" "config_non_compliance" {
  rule      = aws_cloudwatch_event_rule.config_non_compliance.name
  target_id = aws_sns_topic.config_notifications.name
  arn       = aws_sns_topic.config_notifications.arn
}


# ==============================================================================
# Amazon EventBridge (AWS Config configuration item changes)
# ==============================================================================
resource "aws_cloudwatch_event_rule" "config_item_change" {
  name           = "${local.project}-${local.env}-ebd-cfg-item-change"
  description    = "EventBridge rule to capture AWS Config configuration item changes"
  event_bus_name = "default"
  state          = "ENABLED"
  force_destroy  = true

  event_pattern = jsonencode({
    "source" : [
      "aws.config"
    ],
    "detail-type" : [
      "ConfigurationItemChangeNotification",
      "OversizedConfigurationItemChangeNotification"
    ]
  })

  tags = {
    Name = "${local.project}-${local.env}-ebd-cfg-item-change"
  }
}

resource "aws_cloudwatch_event_target" "config_item_change" {
  rule      = aws_cloudwatch_event_rule.config_item_change.name
  target_id = aws_sns_topic.config_notifications.name
  arn       = aws_sns_topic.config_notifications.arn
}


# ===============================================================================
# Amazon EventBridge (AWS CloudTrail check for API calls)
# ===============================================================================
resource "aws_cloudwatch_event_rule" "cloudtrail_check_api_calls" {
  name           = "${local.project}-${local.env}-ebd-ctl-check-api-calls"
  description    = "EventBridge rule to capture AWS CloudTrail API call events"
  event_bus_name = "default"
  state          = "ENABLED"
  force_destroy  = true

  event_pattern = jsonencode({
    "source" : [
      "aws.cloudtrail"
    ],
    "detail-type" : [
      "AWS API Call via CloudTrail"
    ],
    "detail" : {
      "eventSource" : [
        "signin.amazonaws.com",
        "monitoring.amazonaws.com",
        "iam.amazonaws.com",
        "cloudfront.amazonaws.com",
        "acm.amazonaws.com",
        "cognito-idp.amazonaws.com",
        "cognito-identity.amazonaws.com",
        "cognito-sync.amazonaws.com",
        "elasticloadbalancing.amazonaws.com",
        "ec2.amazonaws.com",
        "ecs.amazonaws.com",
        "ecs-task.amazonaws.com",
        "ecr.amazonaws.com",
        "elasticache.amazonaws.com",
        "rds.amazonaws.com",
        "lambda.amazonaws.com",
        "kms.amazonaws.com",
        "efs.amazonaws.com",
        "s3.amazonaws.com",
        "ses.amazonaws.com",
        "sns.amazonaws.com",
        "ssm.amazonaws.com",
        "secretsmanager.amazonaws.com",
        "logs.amazonaws.com",
        "wafv2.amazonaws.com",
        "backup.amazonaws.com",
      ]
    }
  })

  tags = {
    Name = "${local.project}-${local.env}-ebd-ctl-check-api-calls"
  }
}

resource "aws_cloudwatch_event_target" "cloudtrail_check_api_calls" {
  rule      = aws_cloudwatch_event_rule.cloudtrail_check_api_calls.name
  target_id = aws_sns_topic.event_notifications_audit.name
  arn       = aws_sns_topic.event_notifications_audit.arn
}


# ===============================================================================
# Amazon EventBridge (Amazon GuardDuty findings)
# ===============================================================================
resource "aws_cloudwatch_event_rule" "guardduty_findings" {
  name           = "${local.project}-${local.env}-ebd-gdt-findings"
  description    = "EventBridge rule to capture Amazon GuardDuty findings"
  event_bus_name = "default"
  state          = "ENABLED"

  event_pattern = jsonencode({
    "source" : [
      "aws.guardduty"
    ],
    "detail-type" : [
      "GuardDuty Finding"
    ]
  })

  tags = {
    Name = "${local.project}-${local.env}-ebd-gdt-findings"
  }
}

resource "aws_cloudwatch_event_target" "guardduty_findings" {
  rule      = aws_cloudwatch_event_rule.guardduty_findings.name
  target_id = aws_sns_topic.event_notifications_audit.name
  arn       = aws_sns_topic.event_notifications_audit.arn
}


# ===============================================================================
# Amazon EventBridge (Amazon Inspector findings)
# ===============================================================================
resource "aws_cloudwatch_event_rule" "inspector_findings" {
  name           = "${local.project}-${local.env}-ebd-inspector-findings"
  description    = "EventBridge rule to capture Amazon Inspector findings"
  event_bus_name = "default"
  state          = "ENABLED"

  event_pattern = jsonencode({
    "source" : [
      "aws.inspector2"
    ],
    "detail-type" : [
      "Inspector2 Finding"
    ]
  })

  tags = {
    Name = "${local.project}-${local.env}-ebd-inspector-findings"
  }
}

resource "aws_cloudwatch_event_target" "inspector_findings" {
  rule      = aws_cloudwatch_event_rule.inspector_findings.name
  target_id = aws_sns_topic.event_notifications_audit.name
  arn       = aws_sns_topic.event_notifications_audit.arn
}


# ===============================================================================
# Amazon EventBridge (AWS Config non-compliance events - ap-northeast-3)
# ===============================================================================
resource "aws_cloudwatch_event_rule" "config_non_compliance_osaka" {
  provider       = aws.osaka
  name           = "${local.project}-${local.env}-ebd-cfg-non-compliance-${local.dr_region}"
  description    = "EventBridge rule to capture AWS Config non-compliance events"
  event_bus_name = "default"
  state          = "ENABLED"

  event_pattern = jsonencode({
    source = [
      "aws.config"
    ],
    "detail-type" = [
      "Config Rules Compliance Change"
    ],
    "detail" = {
      "complianceType" = [
        "NON_COMPLIANT"
      ]
    }
  })

  tags = {
    Name = "${local.project}-${local.env}-ebd-cfg-non-compliance-${local.dr_region}"
  }
}


# ===============================================================================
# Amazon EventBridge (Amazon GuardDuty findings - ap-northeast-3)
# ===============================================================================
resource "aws_cloudwatch_event_rule" "guardduty_findings_osaka" {
  provider       = aws.osaka
  name           = "${local.project}-${local.env}-ebd-gdt-findings-${local.dr_region}"
  description    = "EventBridge rule to capture Amazon GuardDuty findings"
  event_bus_name = "default"
  state          = "ENABLED"

  event_pattern = jsonencode({
    source = [
      "aws.guardduty"
    ],
    "detail-type" = [
      "GuardDuty Finding"
    ]
  })

  tags = {
    Name = "${local.project}-${local.env}-ebd-gdt-findings-${local.dr_region}"
  }
}


# ===============================================================================
# Amazon EventBridge (Amazon Inspector findings - ap-northeast-3)
# ===============================================================================
resource "aws_cloudwatch_event_rule" "inspector_findings_osaka" {
  provider       = aws.osaka
  name           = "${local.project}-${local.env}-ebd-inspector-findings-${local.dr_region}"
  description    = "EventBridge rule to capture Amazon Inspector findings"
  event_bus_name = "default"
  state          = "ENABLED"

  event_pattern = jsonencode({
    source = [
      "aws.inspector2"
    ],
    "detail-type" = [
      "Inspector2 Finding"
    ]
  })

  tags = {
    Name = "${local.project}-${local.env}-ebd-inspector-findings-${local.dr_region}"
  }
}


# ===============================================================================
# Amazon EventBridge target for AWS Config non-compliance events (ap-northeast-3)
# ===============================================================================
resource "aws_cloudwatch_event_target" "config_non_compliance_osaka" {
  provider  = aws.osaka
  rule      = aws_cloudwatch_event_rule.config_non_compliance_osaka.name
  target_id = aws_sns_topic.notifications_osaka.name
  arn       = aws_sns_topic.notifications_osaka.arn

  depends_on = [
    aws_sns_topic_policy.notifications_osaka,
  ]
}


# ===============================================================================
# Amazon EventBridge target for Amazon GuardDuty findings (ap-northeast-3)
# ===============================================================================
resource "aws_cloudwatch_event_target" "guardduty_findings_osaka" {
  provider  = aws.osaka
  rule      = aws_cloudwatch_event_rule.guardduty_findings_osaka.name
  target_id = aws_sns_topic.notifications_osaka.name
  arn       = aws_sns_topic.notifications_osaka.arn

  depends_on = [
    aws_sns_topic_policy.notifications_osaka,
  ]
}


# ===============================================================================
# Amazon EventBridge target for Amazon Inspector findings (ap-northeast-3)
# ===============================================================================
resource "aws_cloudwatch_event_target" "inspector_findings_osaka" {
  provider  = aws.osaka
  rule      = aws_cloudwatch_event_rule.inspector_findings_osaka.name
  target_id = aws_sns_topic.notifications_osaka.name
  arn       = aws_sns_topic.notifications_osaka.arn

  depends_on = [
    aws_sns_topic_policy.notifications_osaka,
  ]
}


# ===============================================================================
# Amazon EventBridge (AWS Config non-compliance events - us-east-1)
# ===============================================================================
resource "aws_cloudwatch_event_rule" "config_non_compliance_virginia" {
  provider       = aws.virginia
  name           = "${local.project}-${local.env}-ebd-cfg-non-compliance-${local.global_region}"
  description    = "EventBridge rule to capture AWS Config non-compliance events"
  event_bus_name = "default"
  state          = "ENABLED"

  event_pattern = jsonencode({
    source = [
      "aws.config"
    ],
    "detail-type" = [
      "Config Rules Compliance Change"
    ],
    "detail" = {
      "complianceType" = [
        "NON_COMPLIANT"
      ]
    }
  })

  tags = {
    Name = "${local.project}-${local.env}-ebd-cfg-non-compliance-${local.global_region}"
  }
}


# ===============================================================================
# Amazon EventBridge (Amazon GuardDuty findings - us-east-1)
# ===============================================================================
resource "aws_cloudwatch_event_rule" "guardduty_findings_virginia" {
  provider       = aws.virginia
  name           = "${local.project}-${local.env}-ebd-gdt-findings-${local.global_region}"
  description    = "EventBridge rule to capture Amazon GuardDuty findings"
  event_bus_name = "default"
  state          = "ENABLED"

  event_pattern = jsonencode({
    source = [
      "aws.guardduty"
    ],
    "detail-type" = [
      "GuardDuty Finding"
    ]
  })

  tags = {
    Name = "${local.project}-${local.env}-ebd-gdt-findings-${local.global_region}"
  }
}


# ===============================================================================
# Amazon EventBridge (Amazon Inspector findings - us-east-1)
# ===============================================================================
resource "aws_cloudwatch_event_rule" "inspector_findings_virginia" {
  provider       = aws.virginia
  name           = "${local.project}-${local.env}-ebd-inspector-findings-${local.global_region}"
  description    = "EventBridge rule to capture Amazon Inspector findings"
  event_bus_name = "default"
  state          = "ENABLED"

  event_pattern = jsonencode({
    source = [
      "aws.inspector2"
    ],
    "detail-type" = [
      "Inspector2 Finding"
    ]
  })

  tags = {
    Name = "${local.project}-${local.env}-ebd-inspector-findings-${local.global_region}"
  }
}


# ===============================================================================
# Amazon EventBridge target for AWS Config non-compliance events (us-east-1)
# ===============================================================================
resource "aws_cloudwatch_event_target" "config_non_compliance_virginia" {
  provider  = aws.virginia
  rule      = aws_cloudwatch_event_rule.config_non_compliance_virginia.name
  target_id = aws_sns_topic.notifications_virginia.name
  arn       = aws_sns_topic.notifications_virginia.arn

  depends_on = [
    aws_sns_topic_policy.notifications_virginia,
  ]
}


# ===============================================================================
# Amazon EventBridge target for Amazon GuardDuty findings (us-east-1)
# ===============================================================================
resource "aws_cloudwatch_event_target" "guardduty_findings_virginia" {
  provider  = aws.virginia
  rule      = aws_cloudwatch_event_rule.guardduty_findings_virginia.name
  target_id = aws_sns_topic.notifications_virginia.name
  arn       = aws_sns_topic.notifications_virginia.arn

  depends_on = [
    aws_sns_topic_policy.notifications_virginia,
  ]
}


# ===============================================================================
# Amazon EventBridge target for Amazon Inspector findings (us-east-1)
# ===============================================================================
resource "aws_cloudwatch_event_target" "inspector_findings_virginia" {
  provider  = aws.virginia
  rule      = aws_cloudwatch_event_rule.inspector_findings_virginia.name
  target_id = aws_sns_topic.notifications_virginia.name
  arn       = aws_sns_topic.notifications_virginia.arn

  depends_on = [
    aws_sns_topic_policy.notifications_virginia,
  ]
}
