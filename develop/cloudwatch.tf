# ===============================================================================
# Amazon CloudWatch Log group for Amazon ECS
# ===============================================================================
resource "aws_cloudwatch_log_group" "fargate_app" {
  for_each          = local.fargate_app_cloudwatch_log_group
  name              = "${local.project}-${local.env}-cwt-${each.key}-cwtlog"
  retention_in_days = local.retention_in_days
  log_group_class   = "STANDARD"

  tags = {
    Name = "${local.project}-${local.env}-cwt-${each.key}-cwtlog"
  }
}

resource "aws_cloudwatch_log_stream" "fargate_app" {
  for_each       = local.fargate_app_cloudwatch_log_group
  name           = "${local.project}-${local.env}-cwt-${each.key}-cwtstream"
  log_group_name = "${local.project}-${local.env}-cwt-${each.key}-cwtlog"
}

resource "aws_cloudwatch_log_subscription_filter" "fargate_app_to_lambda" {
  for_each        = local.fargate_app_cloudwatch_log_group
  name            = "${local.project}-${local.env}-cwt-${each.key}-to-lmd"
  log_group_name  = "${local.project}-${local.env}-cwt-${each.key}-cwtlog"
  filter_pattern  = "{ $.level_name = \"ERROR\" || $.level_name = \"CRITICAL\" || $.level_name = \"ALERT\" || $.level_name = \"EMERGENCY\" }"
  destination_arn = aws_lambda_function.lambda_log_error_alert.arn
}

resource "aws_cloudwatch_log_subscription_filter" "fargate_app_to_firehose" {
  for_each        = local.fargate_app_cloudwatch_log_group
  name            = "${local.project}-${local.env}-cwt-${each.key}-to-adf"
  log_group_name  = aws_cloudwatch_log_group.fargate_app[each.key].name
  filter_pattern  = ""
  destination_arn = aws_kinesis_firehose_delivery_stream.ecs_logs_app[each.key].arn
  role_arn        = aws_iam_role.cloudwatch_logs_to_amazon_data_firehose.arn
  distribution    = "ByLogStream"

  depends_on = [
    aws_iam_role_policy_attachment.cloudwatch_logs_to_amazon_data_firehose,
  ]
}

resource "aws_cloudwatch_log_group" "fargate_nginx" {
  for_each          = local.fargate_nginx_cloudwatch_log_group
  name              = "${local.project}-${local.env}-cwt-${each.key}-cwtlog"
  retention_in_days = local.retention_in_days
  log_group_class   = "STANDARD"

  tags = {
    Name = "${local.project}-${local.env}-cwt-${each.key}-cwtlog"
  }
}

resource "aws_cloudwatch_log_stream" "fargate_nginx" {
  for_each       = local.fargate_nginx_cloudwatch_log_group
  name           = "${local.project}-${local.env}-cwt-${each.key}-cwtstream"
  log_group_name = "${local.project}-${local.env}-cwt-${each.key}-cwtlog"
}

resource "aws_cloudwatch_log_subscription_filter" "fargate_nginx_to_lambda" {
  for_each        = local.fargate_nginx_cloudwatch_log_group
  name            = "${local.project}-${local.env}-cwt-${each.key}-to-lmd"
  log_group_name  = "${local.project}-${local.env}-cwt-${each.key}-cwtlog"
  filter_pattern  = "{ $.status = \"4*\" || $.status = \"5*\" || $.request_time >= 3.000 }"
  destination_arn = aws_lambda_function.lambda_log_error_alert.arn
}

resource "aws_cloudwatch_log_subscription_filter" "fargate_nginx_to_firehose" {
  for_each        = local.fargate_nginx_cloudwatch_log_group
  name            = "${local.project}-${local.env}-cwt-${each.key}-to-adf"
  log_group_name  = aws_cloudwatch_log_group.fargate_nginx[each.key].name
  filter_pattern  = ""
  destination_arn = aws_kinesis_firehose_delivery_stream.ecs_logs_nginx[each.key].arn
  role_arn        = aws_iam_role.cloudwatch_logs_to_amazon_data_firehose.arn
  distribution    = "ByLogStream"

  depends_on = [
    aws_iam_role_policy_attachment.cloudwatch_logs_to_amazon_data_firehose,
  ]
}


# ===============================================================================
# Amazon CloudWatch Log group for Amazon RDS / Amazon Aurora
# ===============================================================================
resource "aws_cloudwatch_log_group" "rds" {
  for_each          = local.aurora_cloudwatch_log_group
  name              = "/aws/rds/cluster/${aws_rds_cluster.aurora.cluster_identifier}/${each.key}-cwtlog"
  retention_in_days = local.retention_in_days
  log_group_class   = "STANDARD"

  tags = {
    Name = "/aws/rds/cluster/${aws_rds_cluster.aurora.cluster_identifier}/${each.key}-cwtlog"
  }
}

resource "aws_cloudwatch_log_stream" "rds" {
  for_each       = local.aurora_cloudwatch_log_group
  name           = "${local.project}-${local.env}-cwt-rds-${each.key}-cwtstream"
  log_group_name = aws_cloudwatch_log_group.rds[each.key].name
}

resource "aws_cloudwatch_log_subscription_filter" "rds_to_lambda" {
  for_each        = local.aurora_cloudwatch_log_group
  name            = "${local.project}-${local.env}-cwt-rds-${each.key}-to-lmd"
  log_group_name  = aws_cloudwatch_log_group.rds[each.key].name
  filter_pattern  = "?Warning ?Error"
  destination_arn = aws_lambda_function.lambda_log_error_alert.arn
}

resource "aws_cloudwatch_log_subscription_filter" "rds_to_firehose" {
  for_each        = local.aurora_adf_stream_arns
  name            = "${local.project}-${local.env}-cwt-rds-${each.key}-to-adf"
  log_group_name  = aws_cloudwatch_log_group.rds[each.key].name
  filter_pattern  = ""
  destination_arn = each.value
  role_arn        = aws_iam_role.cloudwatch_logs_to_amazon_data_firehose.arn
  distribution    = "ByLogStream"

  depends_on = [
    aws_iam_role_policy_attachment.cloudwatch_logs_to_amazon_data_firehose,
  ]
}


# ===============================================================================
# Amazon CloudWatch Log group for Amazon ElastiCache
# ===============================================================================
resource "aws_cloudwatch_log_group" "elasticache" {
  name              = "/aws/elasticache/${local.project}-${local.env}-elc-redis-cluster"
  retention_in_days = local.retention_in_days
  log_group_class   = "STANDARD"

  tags = {
    Name = "/aws/elasticache/${local.project}-${local.env}-elc-redis-cluster"
  }
}

resource "aws_cloudwatch_log_stream" "elasticache" {
  name           = "${local.project}-${local.env}-cwt-elc-redis-cwtstream"
  log_group_name = aws_cloudwatch_log_group.elasticache.name
}

resource "aws_cloudwatch_log_subscription_filter" "elasticache_to_lambda" {
  name            = "${local.project}-${local.env}-cwt-elc-redis-to-lmd"
  log_group_name  = aws_cloudwatch_log_group.elasticache.name
  filter_pattern  = "?Warning ?Error"
  destination_arn = aws_lambda_function.lambda_log_error_alert.arn
}

resource "aws_cloudwatch_log_subscription_filter" "elasticache_to_firehose" {
  name            = "${local.project}-${local.env}-cwt-elc-redis-to-adf"
  log_group_name  = aws_cloudwatch_log_group.elasticache.name
  filter_pattern  = ""
  destination_arn = aws_kinesis_firehose_delivery_stream.elasticache_logs.arn
  role_arn        = aws_iam_role.cloudwatch_logs_to_amazon_data_firehose.arn
  distribution    = "ByLogStream"

  depends_on = [
    aws_iam_role_policy_attachment.cloudwatch_logs_to_amazon_data_firehose,
  ]
}


# ===============================================================================
# Amazon CloudWatch Log group for AWS Lambda Functions
# ===============================================================================
resource "aws_cloudwatch_log_group" "lambda_functions" {
  for_each          = local.lambda_functions
  name              = "/aws/lambda/${each.key}-cwtlog"
  retention_in_days = local.retention_in_days
  log_group_class   = "STANDARD"

  tags = {
    Name = "/aws/lambda/${each.key}-cwtlog"
  }
}

resource "aws_cloudwatch_log_group" "lambda_runtime" {
  for_each          = local.lambda_functions
  name              = "/aws/lambda/${each.key}"
  retention_in_days = local.retention_in_days
  log_group_class   = "STANDARD"

  tags = {
    Name = "/aws/lambda/${each.key}"
  }
}

resource "aws_cloudwatch_log_stream" "lambda_functions" {
  for_each       = local.lambda_functions
  name           = "${local.project}-${local.env}-cwt-lmd-${each.key}-cwtstream"
  log_group_name = aws_cloudwatch_log_group.lambda_runtime[each.key].name
}

resource "aws_cloudwatch_log_subscription_filter" "lambda_functions_to_lambda" {
  for_each        = setsubtract(local.lambda_functions, toset(["lmd-cwt-log-error-alert"]))
  name            = "${local.project}-${local.env}-cwt-${each.key}-to-lmd"
  log_group_name  = aws_cloudwatch_log_group.lambda_runtime[each.key].name
  filter_pattern  = "ERROR"
  destination_arn = aws_lambda_function.lambda_log_error_alert.arn

  depends_on = [
    aws_lambda_permission.lambda_cloudwatch_app,
  ]
}

resource "aws_cloudwatch_log_subscription_filter" "lambda_function_to_firehose" {
  for_each        = local.lambda_functions
  name            = "${local.project}-${local.env}-cwt-${each.key}-to-adf"
  log_group_name  = aws_cloudwatch_log_group.lambda_runtime[each.key].name
  filter_pattern  = ""
  destination_arn = aws_kinesis_firehose_delivery_stream.lambda_logs[each.key].arn
  role_arn        = aws_iam_role.cloudwatch_logs_to_amazon_data_firehose.arn
  distribution    = "ByLogStream"

  depends_on = [
    aws_iam_role_policy_attachment.cloudwatch_logs_to_amazon_data_firehose,
  ]
}


# ===============================================================================
# Amazon CloudWatch Log group for Amazon SES
# ===============================================================================
resource "aws_cloudwatch_log_group" "ses" {
  name              = "${local.project}-${local.env}-cwt-ses-cwtlog"
  retention_in_days = local.retention_in_days
  log_group_class   = "STANDARD"

  tags = {
    Name = "${local.project}-${local.env}-cwt-ses-cwtlog"
  }
}

resource "aws_cloudwatch_log_stream" "ses" {
  name           = "${local.project}-${local.env}-cwt-ses-cwtstream"
  log_group_name = aws_cloudwatch_log_group.ses.name
}

resource "aws_cloudwatch_log_subscription_filter" "ses_to_lambda" {
  name            = "${local.project}-${local.env}-cwt-ses-to-lmd"
  log_group_name  = aws_cloudwatch_log_group.ses.name
  filter_pattern  = "?bounce ?complaint"
  destination_arn = aws_lambda_function.lambda_log_error_alert.arn
}

resource "aws_cloudwatch_log_subscription_filter" "ses_to_firehose" {
  name            = "${local.project}-${local.env}-cwt-ses-to-adf"
  log_group_name  = aws_cloudwatch_log_group.ses.name
  filter_pattern  = ""
  destination_arn = aws_kinesis_firehose_delivery_stream.ses_event_logs.arn
  role_arn        = aws_iam_role.cloudwatch_logs_to_amazon_data_firehose.arn
  distribution    = "ByLogStream"

  depends_on = [
    aws_iam_role_policy_attachment.cloudwatch_logs_to_amazon_data_firehose,
  ]
}


# ===============================================================================
# Amazon CloudWatch Log group for Amazon SNS
# ===============================================================================
resource "aws_cloudwatch_log_group" "sns" {
  name              = "${local.project}-${local.env}-cwt-sns-cwtlog"
  retention_in_days = local.retention_in_days
  log_group_class   = "STANDARD"

  tags = {
    Name = "${local.project}-${local.env}-cwt-sns-cwtlog"
  }
}

resource "aws_cloudwatch_log_stream" "sns" {
  name           = "${local.project}-${local.env}-cwt-sns-cwtstream"
  log_group_name = aws_cloudwatch_log_group.sns.name
}

resource "aws_cloudwatch_log_subscription_filter" "sns_to_lambda" {
  name            = "${local.project}-${local.env}-cwt-sns-to-lmd"
  log_group_name  = aws_cloudwatch_log_group.sns.name
  filter_pattern  = ""
  destination_arn = aws_lambda_function.lambda_log_error_alert.arn
}

resource "aws_cloudwatch_log_subscription_filter" "sns_to_firehose" {
  name            = "${local.project}-${local.env}-cwt-sns-to-adf"
  log_group_name  = aws_cloudwatch_log_group.sns.name
  filter_pattern  = ""
  destination_arn = aws_kinesis_firehose_delivery_stream.sns_event_logs.arn
  role_arn        = aws_iam_role.cloudwatch_logs_to_amazon_data_firehose.arn
  distribution    = "ByLogStream"

  depends_on = [
    aws_iam_role_policy_attachment.cloudwatch_logs_to_amazon_data_firehose,
  ]
}


# ===============================================================================
# Amazon CloudWatch Log group for Amazon Cognito
# ===============================================================================
resource "aws_cloudwatch_log_group" "cognito" {
  name              = "${local.project}-${local.env}-cwt-cgt-cwtlog"
  retention_in_days = local.retention_in_days
  log_group_class   = "STANDARD"

  tags = {
    Name = "${local.project}-${local.env}-cwt-cgt-cwtlog"
  }
}

resource "aws_cloudwatch_log_stream" "cognito" {
  name           = "${local.project}-${local.env}-cwt-cgt-cwtstream"
  log_group_name = aws_cloudwatch_log_group.cognito.name
}

resource "aws_cloudwatch_log_subscription_filter" "cognito_to_lambda" {
  name            = "${local.project}-${local.env}-cwt-cgt-to-lmd"
  log_group_name  = aws_cloudwatch_log_group.cognito.name
  filter_pattern  = ""
  destination_arn = aws_lambda_function.lambda_log_error_alert.arn
}

resource "aws_cloudwatch_log_subscription_filter" "cognito_to_firehose" {
  name            = "${local.project}-${local.env}-cwt-cgt-to-adf"
  log_group_name  = aws_cloudwatch_log_group.cognito.name
  filter_pattern  = ""
  destination_arn = aws_kinesis_firehose_delivery_stream.cognito_logs.arn
  role_arn        = aws_iam_role.cloudwatch_logs_to_amazon_data_firehose.arn
  distribution    = "ByLogStream"

  depends_on = [
    aws_iam_role_policy_attachment.cloudwatch_logs_to_amazon_data_firehose,
  ]
}


# ===============================================================================
# Amazon CloudWatch Log group for Amazon Data Firehose
# ===============================================================================
resource "aws_cloudwatch_log_group" "adf" {
  name              = "/aws/kinesisfirehose/${local.project}-${local.env}-cwtlog"
  retention_in_days = local.retention_in_days
  log_group_class   = "STANDARD"

  tags = {
    Name = "/aws/kinesisfirehose/${local.project}-${local.env}-cwtlog"
  }
}

resource "aws_cloudwatch_log_stream" "adf" {
  name           = "${local.project}-${local.env}-cwt-adf-cwtstream"
  log_group_name = aws_cloudwatch_log_group.adf.name
}


# ================================================================================
# Amazon CloudWatch Log group for Amazon EC2 Bastion
# ================================================================================
resource "aws_cloudwatch_log_group" "ec2_bastion" {
  name              = "${local.project}-${local.env}-cwt-ec2-bastion-cwtlog"
  retention_in_days = local.retention_in_days
  log_group_class   = "STANDARD"

  tags = {
    Name = "${local.project}-${local.env}-cwt-ec2-bastion-cwtlog"
  }
}

resource "aws_cloudwatch_log_stream" "ec2_bastion" {
  name           = "${local.project}-${local.env}-cwt-ec2-bastion-cwtstream"
  log_group_name = aws_cloudwatch_log_group.ec2_bastion.name
}

resource "aws_cloudwatch_log_subscription_filter" "ec2_bastion_to_lambda" {
  name            = "${local.project}-${local.env}-cwt-ec2-bastion-to-lmd"
  log_group_name  = aws_cloudwatch_log_group.ec2_bastion.name
  filter_pattern  = ""
  destination_arn = aws_lambda_function.lambda_log_error_alert.arn
}

resource "aws_cloudwatch_log_subscription_filter" "ec2_bastion_to_firehose" {
  name            = "${local.project}-${local.env}-cwt-ec2-bastion-to-adf"
  log_group_name  = aws_cloudwatch_log_group.ec2_bastion.name
  filter_pattern  = ""
  destination_arn = aws_kinesis_firehose_delivery_stream.bastion_logs.arn
  role_arn        = aws_iam_role.cloudwatch_logs_to_amazon_data_firehose.arn
  distribution    = "ByLogStream"

  depends_on = [
    aws_iam_role_policy_attachment.cloudwatch_logs_to_amazon_data_firehose,
  ]
}


# ===============================================================================
# Amazon CloudWatch Metrics for Amazon ECS (app)
# ===============================================================================
resource "aws_cloudwatch_metric_alarm" "app_cpu_high" {
  alarm_name          = "${local.project}-${local.env}-cwt-ecs-app-cpu-high-alarm"
  alarm_description   = "Alarm when ECS app CPUUtilization exceeds 80%"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Maximum"
  threshold           = 80
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  dimensions = {
    ClusterName = aws_ecs_cluster.main.name
    ServiceName = aws_ecs_service.fargate_app.name
  }

  alarm_actions = [
    aws_appautoscaling_policy.fargate_app_scale_out.arn,
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-ecs-app-cpu-high-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "app_cpu_low" {
  alarm_name          = "${local.project}-${local.env}-cwt-ecs-app-cpu-low-alarm"
  alarm_description   = "Alarm when ECS app CPUUtilization is below 15%"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 10
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Maximum"
  threshold           = 15
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 10

  dimensions = {
    ClusterName = aws_ecs_cluster.main.name
    ServiceName = aws_ecs_service.fargate_app.name
  }

  alarm_actions = [
    aws_appautoscaling_policy.fargate_app_scale_in.arn,
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-ecs-app-cpu-low-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "app_memory_high" {
  alarm_name          = "${local.project}-${local.env}-cwt-ecs-app-memory-high-alarm"
  alarm_description   = "Alarm when ECS app MemoryUtilization exceeds 80%"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "MemoryUtilization"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Maximum"
  threshold           = 80
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  dimensions = {
    ClusterName = aws_ecs_cluster.main.name
    ServiceName = aws_ecs_service.fargate_app.name
  }

  alarm_actions = [
    aws_appautoscaling_policy.fargate_app_scale_out.arn,
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-ecs-app-memory-high-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "app_deployment_failed" {
  alarm_name          = "${local.project}-${local.env}-cwt-ecs-app-deployment-failed-alarm"
  alarm_description   = "Alarm when ECS app deployment failed"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "DeploymentFailed"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Maximum"
  threshold           = 1
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 1

  dimensions = {
    ClusterName = aws_ecs_cluster.main.name
    ServiceName = "fargate-app"
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-ecs-app-deployment-failed-alarm"
  }
}


# ===============================================================================
# Amazon CloudWatch Metrics for Amazon ECS (cron)
# ===============================================================================
resource "aws_cloudwatch_metric_alarm" "cron_cpu_high" {
  alarm_name          = "${local.project}-${local.env}-cwt-ecs-cron-cpu-high-alarm"
  alarm_description   = "Alarm when ECS cron CPUUtilization exceeds 80%"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Maximum"
  threshold           = 80
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  dimensions = {
    ClusterName = aws_ecs_cluster.main.name
    ServiceName = aws_ecs_service.fargate_cron.name
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-ecs-cron-cpu-high-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "cron_memory_high" {
  alarm_name          = "${local.project}-${local.env}-cwt-ecs-cron-memory-high-alarm"
  alarm_description   = "Alarm when ECS cron MemoryUtilization exceeds 80%"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "MemoryUtilization"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Maximum"
  threshold           = 80
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  dimensions = {
    ClusterName = aws_ecs_cluster.main.name
    ServiceName = aws_ecs_service.fargate_cron.name
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-ecs-cron-memory-high-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "cron_deployment_failed" {
  alarm_name          = "${local.project}-${local.env}-cwt-ecs-cron-deployment-failed-alarm"
  alarm_description   = "Alarm when ECS cron deployment failed"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "DeploymentFailed"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Maximum"
  threshold           = 1
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 1

  dimensions = {
    ClusterName = aws_ecs_cluster.main.name
    ServiceName = "fargate-cron"
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-ecs-cron-deployment-failed-alarm"
  }
}


# ===============================================================================
# Amazon CloudWatch Metrics for Amazon ECS (queue)
# ===============================================================================
resource "aws_cloudwatch_metric_alarm" "queue_cpu_high" {
  alarm_name          = "${local.project}-${local.env}-cwt-ecs-queue-cpu-high-alarm"
  alarm_description   = "Alarm when ECS queue CPUUtilization exceeds 80%"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Maximum"
  threshold           = 80
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  dimensions = {
    ClusterName = aws_ecs_cluster.main.name
    ServiceName = aws_ecs_service.fargate_queue.name
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-ecs-queue-cpu-high-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "queue_memory_high" {
  alarm_name          = "${local.project}-${local.env}-cwt-ecs-queue-memory-high-alarm"
  alarm_description   = "Alarm when ECS queue MemoryUtilization exceeds 80%"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "MemoryUtilization"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Maximum"
  threshold           = 80
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  dimensions = {
    ClusterName = aws_ecs_cluster.main.name
    ServiceName = aws_ecs_service.fargate_queue.name
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-ecs-queue-memory-high-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "queue_deployment_failed" {
  alarm_name          = "${local.project}-${local.env}-cwt-ecs-queue-deployment-failed-alarm"
  alarm_description   = "Alarm when ECS queue deployment failed"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "DeploymentFailed"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Maximum"
  threshold           = 1
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 1

  dimensions = {
    ClusterName = aws_ecs_cluster.main.name
    ServiceName = "fargate-queue"
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-ecs-queue-deployment-failed-alarm"
  }
}


# ===============================================================================
# Amazon CloudWatch Metrics for Application Load Balancer
# ===============================================================================
resource "aws_cloudwatch_metric_alarm" "alb_healthy_host_count" {
  alarm_name          = "${local.project}-${local.env}-cwt-alb-healthy-host-count-alarm"
  alarm_description   = "Alarm when ALB HealthyHostCount is less than or equal to 0"
  comparison_operator = "LessThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "HealthyHostCount"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  statistic           = "Minimum"
  threshold           = 0
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 1

  dimensions = {
    LoadBalancer = aws_lb.main_external.arn_suffix
    TargetGroup  = aws_lb_target_group.alb_external_tg.arn_suffix
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-alb-healthy-host-count-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "alb_un_healthy_host_count" {
  alarm_name          = "${local.project}-${local.env}-cwt-alb-un-healthy-host-count-alarm"
  alarm_description   = "Alarm when ALB UnHealthyHostCount is greater than or equal to 1"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "UnHealthyHostCount"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  statistic           = "Maximum"
  threshold           = 1
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 1

  dimensions = {
    LoadBalancer = aws_lb.main_external.arn_suffix
    TargetGroup  = aws_lb_target_group.alb_external_tg.arn_suffix
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-alb-un-healthy-host-count-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "alb_rejected_connection" {
  alarm_name          = "${local.project}-${local.env}-cwt-alb-rejected-connection-alarm"
  alarm_description   = "Alarm when ALB RejectedConnectionCount is greater than or equal to 1"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "RejectedConnectionCount"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  statistic           = "Sum"
  threshold           = 1
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  dimensions = {
    LoadBalancer = aws_lb.main_external.arn_suffix
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-alb-rejected-connection-alarm"
  }
}


# ===============================================================================
# Amazon CloudWatch Metrics for Amazon RDS / Amazon Aurora
# ===============================================================================
resource "aws_cloudwatch_metric_alarm" "rds_cpu_high" {
  count               = length(aws_rds_cluster_instance.aurora)
  alarm_name          = "${local.project}-${local.env}-cwt-rds-cpu-high-${count.index + 1}-alarm"
  alarm_description   = "Alarm when Aurora CPUUtilization exceeds 80%"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = 60
  statistic           = "Maximum"
  threshold           = 80
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  dimensions = {
    DBInstanceIdentifier = aws_rds_cluster_instance.aurora[count.index].identifier
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-rds-cpu-high-${count.index + 1}-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "rds_memory_high" {
  count               = length(aws_rds_cluster_instance.aurora)
  alarm_name          = "${local.project}-${local.env}-cwt-rds-memory-high-${count.index + 1}-alarm"
  alarm_description   = "Alarm when Aurora FreeableMemory is less than or equal to 256 MB"
  comparison_operator = "LessThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "FreeableMemory"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Minimum"
  threshold           = 256000000
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  dimensions = {
    DBInstanceIdentifier = aws_rds_cluster_instance.aurora[count.index].identifier
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-rds-memory-high-${count.index + 1}-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "rds_connections_high" {
  count               = length(aws_rds_cluster_instance.aurora)
  alarm_name          = "${local.project}-${local.env}-cwt-rds-connections-high-${count.index + 1}-alarm"
  alarm_description   = "Alarm when Aurora DatabaseConnections is greater than or equal to 80% of max connections"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/RDS"
  period              = 60
  statistic           = "Maximum"
  threshold           = floor(local.rds_max_connections * 0.8)
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  dimensions = {
    DBInstanceIdentifier = aws_rds_cluster_instance.aurora[count.index].identifier
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-rds-connections-high-${count.index + 1}-alarm"
  }
}


# ===============================================================================
# Amazon CloudWatch Metrics for Amazon ElastiCache
# ===============================================================================
resource "aws_cloudwatch_metric_alarm" "elasticache_cpu_high" {
  count               = aws_elasticache_replication_group.redis.num_cache_clusters
  alarm_name          = "${local.project}-${local.env}-cwt-elc-cpu-high-${count.index + 1}-alarm"
  alarm_description   = "Alarm when ElastiCache CPUUtilization exceeds 80%"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ElastiCache"
  period              = 60
  statistic           = "Maximum"
  threshold           = 80
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  dimensions = {
    CacheClusterId = sort(aws_elasticache_replication_group.redis.member_clusters)[count.index]
    CacheNodeId    = "0001"
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-elc-cpu-high-${count.index + 1}-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "elasticache_memory_high" {
  count               = aws_elasticache_replication_group.redis.num_cache_clusters
  alarm_name          = "${local.project}-${local.env}-cwt-elc-memory-high-${count.index + 1}-alarm"
  alarm_description   = "Alarm when ElastiCache DatabaseMemoryUsagePercentage exceeds 80%"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "DatabaseMemoryUsagePercentage"
  namespace           = "AWS/ElastiCache"
  period              = 60
  statistic           = "Maximum"
  threshold           = 80
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  dimensions = {
    CacheClusterId = sort(aws_elasticache_replication_group.redis.member_clusters)[count.index]
    CacheNodeId    = "0001"
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-elc-memory-high-${count.index + 1}-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "elasticache_swap_high" {
  count               = aws_elasticache_replication_group.redis.num_cache_clusters
  alarm_name          = "${local.project}-${local.env}-cwt-elc-swap-high-${count.index + 1}-alarm"
  alarm_description   = "Alarm when ElastiCache SwapUsage exceeds 50000000 bytes"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "SwapUsage"
  namespace           = "AWS/ElastiCache"
  period              = 300
  statistic           = "Maximum"
  threshold           = 50000000
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  dimensions = {
    CacheClusterId = sort(aws_elasticache_replication_group.redis.member_clusters)[count.index]
    CacheNodeId    = "0001"
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-elc-swap-high-${count.index + 1}-alarm"
  }
}


# ===============================================================================
# Amazon CloudWatch Metrics for Amazon SES
# ===============================================================================
resource "aws_cloudwatch_metric_alarm" "ses_complaint_rate" {
  alarm_name          = "${local.project}-${local.env}-cwt-ses-complaint-rate-alarm"
  alarm_description   = "Alarm when SES ComplaintRate exceeds 0.001"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "Reputation.ComplaintRate"
  namespace           = "AWS/SES"
  period              = 300
  statistic           = "Maximum"
  threshold           = 0.001
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 1

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-ses-complaint-rate-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "ses_bounce_rate" {
  alarm_name          = "${local.project}-${local.env}-cwt-ses-bounce-rate-alarm"
  alarm_description   = "Alarm when SES BounceRate exceeds 0.001"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "Reputation.BounceRate"
  namespace           = "AWS/SES"
  period              = 300
  statistic           = "Maximum"
  threshold           = 0.001
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 1

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-ses-bounce-rate-alarm"
  }
}


# ===============================================================================
# Amazon CloudWatch Metrics for AWS Lambda
# ===============================================================================
resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name          = "${local.project}-${local.env}-cwt-lmd-errors-alarm"
  alarm_description   = "Alarm when Lambda Errors exceeds 1"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = 60
  statistic           = "Sum"
  threshold           = 1
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 1

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-lmd-errors-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "lambda_throttles" {
  alarm_name          = "${local.project}-${local.env}-cwt-lmd-throttles-alarm"
  alarm_description   = "Alarm when Lambda Throttles exceeds 1"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "Throttles"
  namespace           = "AWS/Lambda"
  period              = 60
  statistic           = "Sum"
  threshold           = 1
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 1

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-lmd-throttles-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "lambda_concurrent_executions" {
  alarm_name          = "${local.project}-${local.env}-cwt-lmd-concurrent-executions-alarm"
  alarm_description   = "Alarm when Lambda ConcurrentExecutions exceeds 80% of the quota"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "ConcurrentExecutions"
  namespace           = "AWS/Lambda"
  period              = 60
  statistic           = "Maximum"
  threshold           = data.aws_servicequotas_service_quota.lambda_concurrent_executions.value * 0.8
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-lmd-concurrent-executions-alarm"
  }
}

data "aws_servicequotas_service_quota" "lambda_concurrent_executions" {
  quota_name   = "Concurrent executions"
  service_code = "lambda"
}


# ================================================================================
# Amazon CloudWatch Metrics for Amazon EC2 Bastion
# ================================================================================
resource "aws_cloudwatch_metric_alarm" "ec2_bastion_cpu_high" {
  alarm_name          = "${local.project}-${local.env}-cwt-ec2-bastion-cpu-high-alarm"
  alarm_description   = "Alarm when EC2 Bastion CPUUtilization exceeds 80%"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Maximum"
  threshold           = 80
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  dimensions = {
    InstanceId = aws_instance.ec2_bastion.id
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-ec2-bastion-cpu-high-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "ec2_bastion_memory_high" {
  alarm_name          = "${local.project}-${local.env}-cwt-ec2-bastion-memory-high-alarm"
  alarm_description   = "Alarm when EC2 Bastion MemoryUtilization exceeds 80%"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "MemoryUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Maximum"
  threshold           = 80
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  dimensions = {
    InstanceId = aws_instance.ec2_bastion.id
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-ec2-bastion-memory-high-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "ec2_bastion_disk_high" {
  alarm_name          = "${local.project}-${local.env}-cwt-ec2-bastion-disk-high-alarm"
  alarm_description   = "Alarm when EC2 Bastion DiskUtilization exceeds 80%"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "DiskUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Maximum"
  threshold           = 80
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  dimensions = {
    InstanceId = aws_instance.ec2_bastion.id
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-ec2-bastion-disk-high-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "ec2_bastion_status_check_failed" {
  alarm_name          = "${local.project}-${local.env}-cwt-ec2-bastion-status-check-failed-alarm"
  alarm_description   = "Alarm when EC2 Bastion StatusCheckFailed is greater than or equal to 1"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "StatusCheckFailed"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Minimum"
  threshold           = 1
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 2

  dimensions = {
    InstanceId = aws_instance.ec2_bastion.id
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-ec2-bastion-status-check-failed-alarm"
  }
}


# ================================================================================
# Amazon CloudWatch Metrics for Amazon CloudWatch Synthetics Canary Check Access Top Page
# ================================================================================
resource "aws_cloudwatch_metric_alarm" "synthetics_canary_check_access_top_page_failed" {
  alarm_name          = "${local.project}-${local.env}-cwt-syn-canary-check-access-top-page-failed-alarm"
  alarm_description   = "Alarm when the Synthetics Canary check access top page success percent is less than 90%"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 1
  metric_name         = "SuccessPercent"
  namespace           = "CloudWatchSynthetics"
  period              = 300
  statistic           = "Average"
  threshold           = 90
  treat_missing_data  = "breaching"
  datapoints_to_alarm = 1

  dimensions = {
    CanaryName = aws_synthetics_canary.check_access_top_page.name
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-syn-canary-check-access-top-page-failed-alarm"
  }
}


# ================================================================================
# Amazon CloudWatch Metrics for Amazon CloudWatch Synthetics Canary Check Input Top Page
# ================================================================================
resource "aws_cloudwatch_metric_alarm" "synthetics_canary_check_input_top_page_failed" {
  alarm_name          = "${local.project}-${local.env}-cwt-syn-canary-check-input-top-page-failed-alarm"
  alarm_description   = "Alarm when the Synthetics Canary check input top page success percent is less than 90%"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 1
  metric_name         = "SuccessPercent"
  namespace           = "CloudWatchSynthetics"
  period              = 300
  statistic           = "Average"
  threshold           = 90
  treat_missing_data  = "breaching"
  datapoints_to_alarm = 1

  dimensions = {
    CanaryName = aws_synthetics_canary.check_input_top_page.name
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-syn-canary-check-input-top-page-failed-alarm"
  }
}


# ================================================================================
# Amazon CloudWatch Metrics for Amazon Cognito
# ================================================================================
resource "aws_cloudwatch_metric_alarm" "cognito_user_pool_sign_in_failed" {
  alarm_name          = "${local.project}-${local.env}-cwt-cog-user-pool-sign-in-failed-alarm"
  alarm_description   = "Alarm when Cognito User Pool Sign In Failed exceeds 1"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "SignInFailed"
  namespace           = "AWS/Cognito"
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 1

  dimensions = {
    UserPool = aws_cognito_user_pool.main.id
    ClientId = aws_cognito_user_pool_client.main.id
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-cgt-user-pool-sign-in-failed-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "cognito_user_pool_sign_in_success" {
  alarm_name          = "${local.project}-${local.env}-cwt-cog-user-pool-sign-in-success-alarm"
  alarm_description   = "Alarm when Cognito User Pool Sign In Success is less than 90%"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 1
  metric_name         = "SignInSuccess"
  namespace           = "AWS/Cognito"
  period              = 300
  statistic           = "Average"
  threshold           = 90
  treat_missing_data  = "notBreaching"
  datapoints_to_alarm = 1

  dimensions = {
    UserPool = aws_cognito_user_pool.main.id
    ClientId = aws_cognito_user_pool_client.main.id
  }

  alarm_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  ok_actions = [
    aws_sns_topic.metric_alarm.arn,
  ]

  tags = {
    Name = "${local.project}-${local.env}-cwt-cgt-user-pool-sign-in-success-alarm"
  }
}


# ================================================================================
# Amazon CloudFront Access Logs V2 to S3 via Amazon CloudWatch Log Delivery
# ================================================================================
resource "aws_cloudwatch_log_delivery_source" "cloudfront_access_logs_v2" {
  provider     = aws.virginia
  name         = "${local.project}-${local.env}-cwt-cft-access-logs-v2-source"
  log_type     = "ACCESS_LOGS"
  resource_arn = aws_cloudfront_distribution.main.arn

  tags = {
    Name = "${local.project}-${local.env}-cwt-cft-access-logs-v2-source"
  }
}

resource "aws_cloudwatch_log_delivery_destination" "cloudfront_access_logs_v2" {
  provider                  = aws.virginia
  name                      = "${local.project}-${local.env}-cwt-cft-access-logs-v2-destination"
  delivery_destination_type = "S3"
  output_format             = "parquet"

  delivery_destination_configuration {
    destination_resource_arn = "${aws_s3_bucket.cloudfront_logs.arn}/v2/"
  }

  tags = {
    Name = "${local.project}-${local.env}-cwt-cft-access-logs-v2-destination"
  }
}

resource "aws_cloudwatch_log_delivery" "cloudfront_access_logs_v2" {
  provider                 = aws.virginia
  delivery_source_name     = aws_cloudwatch_log_delivery_source.cloudfront_access_logs_v2.name
  delivery_destination_arn = aws_cloudwatch_log_delivery_destination.cloudfront_access_logs_v2.arn

  s3_delivery_configuration {
    suffix_path = "/${data.aws_caller_identity.current.account_id}/{DistributionId}/{yyyy}/{MM}/{dd}/{HH}/"
  }

  tags = {
    Name = "${local.project}-${local.env}-cwt-cft-access-logs-v2-delivery"
  }
}
