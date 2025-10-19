#!/usr/bin/env bash
set -euo pipefail

# Placeholder variables (REPLACE BEFORE USE)
SUBSCRIPTION_ID="00000000-0000-0000-0000-000000000000"
RESOURCE_GROUP_NAME="rg-network-hub"
FIREWALL_POLICY_NAME="fp-egress-hub"
RCG_NAME="rcg-partner-egress"
RULE_COLLECTION_NAME="nrc-partner-egress"
PRIORITY="200"
PARTNER_SERVICE_IP="203.0.113.10"            # <-- REPLACE (no real IPs in repo)
PARTNER_SERVICE_PORT="443"                  # Example port
WORKLOAD_UDR_RG="rg-network-spoke"
WORKLOAD_UDR_NAME="udr-spoke-egress"
NEXT_HOP_IP="198.51.100.4"                       # Hub firewall private IP

# Login & context
# az login
az account set --subscription "$SUBSCRIPTION_ID"

# Create/Update Rule Collection Group with a Network Rule that allows only the partner endpoint
az network firewall policy rule-collection-group create \
  --resource-group "$RESOURCE_GROUP_NAME" \
  --policy-name "$FIREWALL_POLICY_NAME" \
  --name "$RCG_NAME" \
  --priority "$PRIORITY" \
  --location "$(az group show -n "$RESOURCE_GROUP_NAME" --query location -o tsv)" >/dev/null

az network firewall policy rule-collection-group collection add-filter-collection \
  --resource-group "$RESOURCE_GROUP_NAME" \
  --policy-name "$FIREWALL_POLICY_NAME" \
  --rcg-name "$RCG_NAME" \
  --name "$RULE_COLLECTION_NAME" \
  --collection-priority 200 \
  --action Allow \
  --rule-type NetworkRule \
  --ip-protocols TCP \
  --destination-addresses "$PARTNER_SERVICE_IP" \
  --destination-ports "$PARTNER_SERVICE_PORT" \
  --source-addresses "*" >/dev/null

# UDR: ensure default route to firewall (Virtual Appliance next hop)
az network route-table route create \
  --resource-group "$WORKLOAD_UDR_RG" \
  --route-table-name "$WORKLOAD_UDR_NAME" \
  --name "default-to-hub-fw" \
  --address-prefix "0.0.0.0/0" \
  --next-hop-type VirtualAppliance \
  --next-hop-ip-address "$NEXT_HOP_IP" >/dev/null

echo "✅ Deployed RCG '$RCG_NAME' with allowlist for ${PARTNER_SERVICE_IP}:${PARTNER_SERVICE_PORT} and updated UDR."