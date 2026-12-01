# ================================================================================
# Amazon Cognito User Pool Configuration
# ================================================================================
resource "aws_cognito_user_pool" "main" {
  name                     = "${local.project}-${local.env}-cgt-user-pool"
  auto_verified_attributes = ["email"]

  tags = {
    Name = "${local.project}-${local.env}-cgt-user-pool"
  }
}

resource "aws_cognito_user_pool_domain" "main" {
  domain       = "${local.env}.${local.domain}"
  user_pool_id = aws_cognito_user_pool.main.id
}

resource "aws_cognito_user_pool_client" "main" {
  name                                 = "${local.project}-${local.env}-cgt-client"
  user_pool_id                         = aws_cognito_user_pool.main.id
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = ["code", "implicit"]
  allowed_oauth_scopes                 = ["email", "openid"]
  supported_identity_providers         = ["Google"]
  refresh_token_validity               = 30

  callback_urls = [
    "https://${local.domain}/*",
    "https://${local.domain}",
    "https://*.${local.domain}/*",
    "https://*.${local.domain}",
  ]

  logout_urls = [
    "https://${local.domain}/*",
    "https://${local.domain}",
    "https://*.${local.domain}/*",
    "https://*.${local.domain}"
  ]
}

resource "aws_cognito_identity_provider" "main" {
  user_pool_id  = aws_cognito_user_pool.main.id
  provider_name = "Google"
  provider_type = "Google"

  provider_details = {
    client_id     = var.google_client_id
    client_secret = var.google_client_secret
  }

  attribute_mapping = {
    email = "email"
  }
}

resource "aws_cognito_log_delivery_configuration" "main" {
  user_pool_id = aws_cognito_user_pool.main.id

  log_configurations {
    event_source = "userAuthEvents"
    log_level    = "ERROR"

    cloud_watch_logs_configuration {
      log_group_arn = aws_cloudwatch_log_group.cognito.arn
    }
  }
}
