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

# reglas sueltas para que los sg se puedan referenciar sin ciclo
# no hay ssh en ningun sg, se entra por session manager
# el manager no tiene entrada desde internet, al dashboard llego por un tunel de session manager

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

# la victima solo acepta la ip publica de la atacante y no 0.0.0.0/0. es una web
# vulnerable a proposito (lfi, xss, sqli) y abierta a internet la encontrarian
# escaneres automaticos en minutos y la comprometerian de verdad, ademas el ruido
# ajeno ensuciaria las medidas. sigue siendo realista: el ataque va a la ip publica,
# pasa por el igw y llega a la victima como el de un atacante de internet.
# yo veo la web por un tunel de session manager, asi mi trafico no se mezcla
resource "aws_vpc_security_group_ingress_rule" "victim_http" {
  security_group_id = aws_security_group.victim.id
  description       = "ataques desde la ip publica de la atacante"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "${aws_eip.attacker.public_ip}/32"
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
  security_group_id = aws_security_group.attacker.id
  description       = "ataques web contra la ip publica de la victima"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "${aws_eip.victim.public_ip}/32"
}

resource "aws_vpc_security_group_egress_rule" "attacker_https" {
  security_group_id = aws_security_group.attacker.id
  description       = "paquetes, herramientas y session manager"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}
