#!/usr/bin/env bash
set -euo pipefail

LOCATION="southcentralus"                          # San Antonio, fits the Texas scenario
RG="rg-tfstate-proving-ground"
SA="sttfstatepg$(openssl rand -hex 3)"             # must be globally unique, lowercase, 3-24 chars
TAGS="project=proving-ground purpose=tfstate"

az group create -n "$RG" -l "$LOCATION" --tags $TAGS

az storage account create -n "$SA" -g "$RG" -l "$LOCATION" \
  --sku Standard_LRS --kind StorageV2 \
  --min-tls-version TLS1_2 \
  --allow-blob-public-access false \
  --allow-shared-key-access false \
  --tags $TAGS

# Versioning + soft delete so a corrupted or deleted state file can be recovered
az storage account blob-service-properties update --account-name "$SA" -g "$RG" \
  --enable-versioning true \
  --enable-delete-retention true --delete-retention-days 7 \
  --enable-container-delete-retention true --container-delete-retention-days 7

# Access with your Entra identity instead of storage keys
ME=$(az ad signed-in-user show --query id -o tsv)
SCOPE=$(az storage account show -n "$SA" -g "$RG" --query id -o tsv)
az role assignment create --assignee "$ME" --role "Storage Blob Data Contributor" --scope "$SCOPE"

echo "Waiting 60s for the role assignment to take effect..."
sleep 60
az storage container create -n tfstate --account-name "$SA" --auth-mode login

# Protect the state from accidental deletion
az lock create -n do-not-delete -g "$RG" --lock-type CanNotDelete

echo "Storage account name: $SA"