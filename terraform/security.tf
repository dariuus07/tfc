resource "aws_security_group" "manager" {
  name        = "${var.project_name}-manager"
  description = "wazuh e ia local"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-manager"
  }
}

resource "aws_security_group" "victim" {
  name        = "${var.project_name}-victima"
  description = "servidor web vigilado"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-victima"
  }
}

resource "aws_security_group" "attacker" {
  name        = "${var.project_name}-atacante"
  description = "maquina desde la que lanzo los ataques"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-atacante"
  }
}

# reglas sueltas para que manager y victima se puedan referenciar sin ciclo
# no hay ssh en ningun sg, se entra por session manager

resource "aws_vpc_security_group_ingress_rule" "manager_dashboard" {
  security_group_id = aws_security_group.manager.id
  description       = "dashboard de wazuh desde mi ip"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = var.admin_cidr
}

resource "aws_vpc_security_group_ingress_rule" "manager_agent" {
  security_group_id            = aws_security_group.manager.id
  description                  = "agente wazuh desde la victima"
  ip_protocol                  = "tcp"
  from_port                    = 1514
  to_port                      = 1515
  referenced_security_group_id = aws_security_group.victim.id
}

resource "aws_vpc_security_group_egress_rule" "manager_https" {
  security_group_id = aws_security_group.manager.id
  description       = "paquetes, modelos, telegram y session manager"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "victim_http_attacker" {
  #checkov:skip=CKV_AWS_260:el origen es el sg de la atacante, checkov no lee referenced_security_group_id
  security_group_id            = aws_security_group.victim.id
  description                  = "web desde la atacante"
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = aws_security_group.attacker.id
}

# la victima solo acepta mi ip y no 0.0.0.0/0. es una web vulnerable a
# proposito (lfi, xss, sqli) y abierta a internet la encontrarian escaneres
# automaticos en minutos y la comprometerian de verdad, ademas el ruido ajeno
# ensuciaria las medidas. sigue siendo realista: mi trafico entra por internet,
# pasa por el igw y llega a la ip publica de la victima como el de un atacante
resource "aws_vpc_security_group_ingress_rule" "victim_http_admin" {
  security_group_id = aws_security_group.victim.id
  description       = "web desde mi ip"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = var.admin_cidr
}

resource "aws_vpc_security_group_egress_rule" "victim_https" {
  security_group_id = aws_security_group.victim.id
  description       = "paquetes y session manager"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "victim_agent" {
  security_group_id            = aws_security_group.victim.id
  description                  = "agente wazuh hacia el manager"
  ip_protocol                  = "tcp"
  from_port                    = 1514
  to_port                      = 1515
  referenced_security_group_id = aws_security_group.manager.id
}

resource "aws_vpc_security_group_egress_rule" "attacker_http" {
  security_group_id            = aws_security_group.attacker.id
  description                  = "ataques web contra la victima"
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = aws_security_group.victim.id
}

resource "aws_vpc_security_group_egress_rule" "attacker_https" {
  security_group_id = aws_security_group.attacker.id
  description       = "paquetes, herramientas y session manager"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}
