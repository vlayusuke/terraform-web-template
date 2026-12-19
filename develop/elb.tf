# ===============================================================================
# Application Load Balancer
# ===============================================================================
resource "aws_lb" "main_external" {
  name                             = "${local.project}-${local.env}-alb-external"
  internal                         = false
  load_balancer_type               = "application"
  enable_http2                     = true
  enable_cross_zone_load_balancing = true
  enable_deletion_protection       = false

  subnets = [
    for subnet in aws_subnet.main_public :
    subnet.id
  ]

  security_groups = [
    aws_security_group.alb_external.id,
  ]

  access_logs {
    bucket  = aws_s3_bucket.alb_logs.bucket
    prefix  = "${local.env}/alb-access-logs/"
    enabled = true
  }

  connection_logs {
    bucket  = aws_s3_bucket.alb_logs.bucket
    prefix  = "${local.env}/alb-connection-logs/"
    enabled = true
  }

  health_check_logs {
    bucket  = aws_s3_bucket.alb_logs.bucket
    prefix  = "${local.env}/alb-health-check-logs/"
    enabled = true
  }

  tags = {
    Name = "${local.project}-${local.env}-alb-external"
  }
}


# ===============================================================================
# Application Load Balancer Listener
# ===============================================================================
resource "aws_lb_listener" "alb_external_listener" {
  load_balancer_arn = aws_lb.main_external.arn
  port              = 443
  protocol          = "HTTPS"
  alpn_policy       = "HTTP2Preferred"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-Res-2021-06"
  certificate_arn   = aws_acm_certificate.main_alb.arn

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/html"
      status_code  = 404
      message_body = "<html><head><title>404 Not Found</title></head><body><h1>Not Found</h1><hr><address>Apache/2.2.31</address></body></html>"
    }
  }

  depends_on = [
    aws_acm_certificate_validation.main_alb,
  ]

  tags = {
    Name = "${local.project}-${local.env}-alb-external-listener"
  }
}

resource "aws_lb_listener_certificate" "alb_listener_cert" {
  listener_arn    = aws_lb_listener.alb_external_listener.arn
  certificate_arn = aws_acm_certificate.main_alb.arn

  depends_on = [
    aws_lb_listener.alb_external_listener,
  ]
}


# ===============================================================================
# Application Load Balancer Listener Rule
# ===============================================================================
resource "aws_lb_listener_rule" "main" {
  listener_arn = aws_lb_listener.alb_external_listener.arn
  priority     = 1

  condition {
    host_header {
      values = [
        "${local.env}.${local.domain}",
      ]
    }
  }

  condition {
    http_header {
      http_header_name = "X-Origin-Verify"
      values           = concat([random_password.cloudfront_custom_header_value.result], var.cloudfront_origin_previous_header_values)
    }
  }

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.alb_external_tg.arn
  }

  depends_on = [
    aws_lb_listener.alb_external_listener,
    aws_lb_target_group.alb_external_tg,
    aws_cloudfront_distribution.main,
  ]

  tags = {
    Name = "${local.project}-${local.env}-alb-external-listener-rule"
  }
}


# ===============================================================================
# Redirect Setting (WWW Domain to Naked Domain)
# ===============================================================================
resource "aws_lb_listener_rule" "naked" {
  listener_arn = aws_lb_listener.alb_external_listener.arn
  priority     = 2

  condition {
    host_header {
      values = [
        "www.${local.env}.${local.domain}",
      ]
    }
  }

  condition {
    http_header {
      http_header_name = "X-Origin-Verify"
      values           = concat([random_password.cloudfront_custom_header_value.result], var.cloudfront_origin_previous_header_values)
    }
  }

  action {
    type = "redirect"
    redirect {
      protocol    = "HTTPS"
      port        = 443
      host        = "${local.env}.${local.domain}"
      query       = ""
      status_code = "HTTP_301"
    }
  }

  depends_on = [
    aws_lb_listener.alb_external_listener,
    aws_lb_target_group.alb_external_tg,
  ]

  tags = {
    Name = "${local.project}-${local.env}-alb-external-listener-rule-redirect"
  }
}


# ===============================================================================
# Application Load Balancer Target Group
# ===============================================================================
resource "aws_lb_target_group" "alb_external_tg" {
  name                              = "${local.project}-${local.env}-alb-external-tg"
  target_type                       = "ip"
  port                              = 80
  protocol                          = "HTTP"
  vpc_id                            = aws_vpc.main.id
  load_balancing_algorithm_type     = "round_robin"
  load_balancing_cross_zone_enabled = "use_load_balancer_configuration"
  deregistration_delay              = 115

  stickiness {
    type            = "lb_cookie"
    cookie_duration = 86400
    enabled         = true
  }

  health_check {
    healthy_threshold   = 3
    unhealthy_threshold = 3
    path                = "/"
    interval            = 30
    timeout             = 6
  }

  depends_on = [
    aws_lb.main_external,
  ]

  tags = {
    Name = "${local.project}-${local.env}-alb-external-tg"
  }
}
