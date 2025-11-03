#!/bin/bash

echo "Nettoyage de l'infrastructure..."
cd terraform
terraform destroy -auto-approve
cd ..
echo "Nettoyage terminé!"