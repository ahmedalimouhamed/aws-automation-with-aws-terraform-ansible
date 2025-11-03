output "instance_public_ips" {
  description = "Public IP addresses des instances"
  value = aws_instance.web_servers[*].public_ip
}

output "instance_public_dns" {
  description = "Public DNS names des instances"
  value = aws_instance.web_servers[*].public_dns
}

output "key_name" {
  description = "Nom de la clé SSH générée"
  value = aws_key_pair.generated_key.key_name
}

output "private_key_path"{
    description = "Chemin vers clé privée"
    value = local_file.tls_private_key.filename
}