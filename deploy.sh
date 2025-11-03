#!/bin/bash
set -e

echo "=== Déploiement AWS avec Terraform et Ansible ==="

# Variables
TERRAFORM_DIR="terraform"
ANSIBLE_DIR="ansible"
KEYS_DIR="keys"

# Création des répertoires
mkdir -p $KEYS_DIR

echo "1. Initialisation de Terraform..."
cd $TERRAFORM_DIR
terraform init

echo "2. Déploiement de l'infrastructure AWS..."
terraform apply -auto-approve

echo "3. Récupération des outputs terraform..."
INSTANCE_IPS=$(terraform output -json instance_public_ips | tr -d '[]" ' | tr ',' '\n')
INSTANCE_DNS=$(terraform output -json instance_public_dns | tr -d '[]" ' | tr ',' '\n')

cd ..

echo "4. Génération de l'inventory Ansible..."
echo "[web_servers]" > $ANSIBLE_DIR/inventory.ini
i=1
for ip in $INSTANCE_IPS; do
  echo "web-server-$i ansible_host=$ip ansible_user=ubuntu ansible_ssh_private_key_file=../keys/aws-key.pem" >> $ANSIBLE_DIR/inventory.ini
  i=$((i+1))
done

echo "" >> $ANSIBLE_DIR/inventory.ini
echo "[web_servers:vars]" >> $ANSIBLE_DIR/inventory.ini
echo "ansible_python_interpreter=/usr/bin/python3" >> $ANSIBLE_DIR/inventory.ini

echo "5. Attente de démarrage des instances..."
sleep 30

echo "6. Configuration avec Ansible..."
cd $ANSIBLE_DIR

echo "Test de connexion aux instances..."
ansible web_servers -m ping -i inventory.ini

echo "Déploiement de la configuration..."
ansible-playbook -i inventory.ini playbook.yml

cd ..

echo "=== Déploiement terminé avec succès! ==="
echo ""
echo "Résumé des instances déployées : "
i=1
for dns in $INSTANCE_DNS; do
    echo "Instance $i : "
    echo "  SSH: ssh -i keys/aws-key.pem ubuntu@$dns"
    echo "  Nginx: http://$dns"
    echo "  Apache: http://$dns:8085"
    echo ""
    i=$((i+1))
done

echo "Informations de connexion MySQL : "
echo "  Root password: password"
echo "  User: appuser"
echo "  Password: password"
echo "  Database: appdb"
