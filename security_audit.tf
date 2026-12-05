resource "aws_s3_bucket" "cloudtrail" {
  bucket = "tt-cloudtrail-logs03122026"

}

resource "aws_cloudtrail" "main" {
  name           = "tt-cloudtrail"
  s3_bucket_name = aws_s3_bucket.cloudtrail.id

  include_global_service_events = true

  is_multi_region_trail = true

  enable_logging = true
}

### Guard Duty 
resource "aws_guardduty_detector" "main" {
  enable = true
}

### AWS Config

resource "aws_s3_bucket" "config" {

  bucket = "tt-config-03122026"
}

resource "aws_config_configuration_recorder" "main" {
  name     = "tt-config"
  role_arn = aws_iam_role.config.arn

  recording_group {
    all_supported = true

    include_global_resource_types = true
  }
}

resource "aws_config_delivery_channel" "main" {

  name = "tt-config-delivery"

  s3_bucket_name = aws_s3_bucket.config.id

  depends_on = [
    aws_s3_bucket_policy.config,
    aws_config_configuration_recorder.main
  ]

}

resource "aws_config_configuration_recorder_status" "main" {
  name = aws_config_configuration_recorder.main.name

  is_enabled = true

  depends_on = [
    aws_config_delivery_channel.main
  ]
}

resource "aws_config_config_rule" "restricted_ssh" {
  name = "restricted-ssh"

  depends_on = [
    aws_config_configuration_recorder_status.main
  ]

  source {
    owner             = "AWS"
    source_identifier = "INCOMING_SSH_DISABLED"
  }
}

### Inspector 
data "aws_caller_identity" "current" {

}

resource "aws_inspector2_enabler" "main" {
  account_ids = [
    data.aws_caller_identity.current.account_id
  ]

  resource_types = [
    "EC2"
  ]
}

### Security hub aggregates Guard Duty, Inpector and AWS Config 
resource "aws_securityhub_account" "main" {
}
