data "aws_iam_policy_document" "ec2_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "manager" {
  name               = "${var.project_name}-manager"
  description        = "rol de la instancia manager"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json

  tags = {
    Name = "${var.project_name}-manager"
  }
}

resource "aws_iam_role_policy_attachment" "manager_ssm" {
  role       = aws_iam_role.manager.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# solo puede leer los dos parametros de telegram. el cifrado es con la clave
# aws/ssm, que deja descifrar a quien tenga permiso de leer el parametro
data "aws_iam_policy_document" "manager_telegram" {
  statement {
    actions = ["ssm:GetParameter"]
    resources = [
      aws_ssm_parameter.telegram_bot_token.arn,
      aws_ssm_parameter.telegram_chat_id.arn,
    ]
  }
}

resource "aws_iam_role_policy" "manager_telegram" {
  name   = "${var.project_name}-manager-telegram"
  role   = aws_iam_role.manager.id
  policy = data.aws_iam_policy_document.manager_telegram.json
}

resource "aws_iam_instance_profile" "manager" {
  name = "${var.project_name}-manager"
  role = aws_iam_role.manager.name

  tags = {
    Name = "${var.project_name}-manager"
  }
}
