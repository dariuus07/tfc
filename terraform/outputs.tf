output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}

output "manager_sg_id" {
  value = aws_security_group.manager.id
}

output "victim_sg_id" {
  value = aws_security_group.victim.id
}

output "attacker_sg_id" {
  value = aws_security_group.attacker.id
}

output "victim_public_ip" {
  value = aws_eip.victim.public_ip
}

output "attacker_public_ip" {
  value = aws_eip.attacker.public_ip
}

output "manager_instance_id" {
  value = aws_instance.manager.id
}

output "manager_private_ip" {
  value = aws_instance.manager.private_ip
}
