resource "aws_cloudwatch_event_rule" "guardduty_high" {

  name = "guardduty-high-findings"

  event_pattern = jsonencode({

    source = ["aws.guardduty"]

    detail = {

      severity = [
        {
          numeric = [">=", 7]
        }
      ]

    }

  })

}

resource "aws_cloudwatch_event_target" "guardduty_sns" {

  rule = aws_cloudwatch_event_rule.guardduty_high.name

  arn = aws_sns_topic.alerts.arn

}

resource "aws_cloudwatch_event_rule" "inspector_high" {

  name = "inspector-high-findings"

  event_pattern = jsonencode({

    source = ["aws.inspector2"]

    detail = {

      severity = [
        "HIGH",
        "CRITICAL"
      ]

    }

  })

}

resource "aws_cloudwatch_event_target" "inspector_sns" {

  rule = aws_cloudwatch_event_rule.inspector_high.name

  arn = aws_sns_topic.alerts.arn

}

resource "aws_cloudwatch_event_rule" "config_noncompliant" {

  name = "config-noncompliant"

  event_pattern = jsonencode({

    source = ["aws.config"]

    detail = {

      newEvaluationResult = {

        complianceType = [
          "NON_COMPLIANT"
        ]

      }

    }

  })

}

resource "aws_cloudwatch_event_target" "config_sns" {

  rule = aws_cloudwatch_event_rule.config_noncompliant.name

  arn = aws_sns_topic.alerts.arn

}
