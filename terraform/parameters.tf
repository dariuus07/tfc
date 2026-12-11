# terraform crea los parametros con un valor de relleno y el real lo pongo yo con
# aws ssm put-parameter --overwrite. uso value_wo porque con value el valor se
# guarda en texto plano en el tfstate, y asi ni el relleno ni el real acaban ahi
resource "aws_ssm_parameter" "telegram_bot_token" {
  name             = "/${var.project_name}/telegram/bot_token"
  description      = "token del bot de telegram"
  type             = "SecureString"
  value_wo         = "cambiar"
  value_wo_version = 1
}

resource "aws_ssm_parameter" "telegram_chat_id" {
  name             = "/${var.project_name}/telegram/chat_id"
  description      = "chat de telegram al que llegan los avisos"
  type             = "SecureString"
  value_wo         = "cambiar"
  value_wo_version = 1
}
