#!/bin/bash

echo "Run - source vault-get.sh before, to get Nexus and OCP credentials from Vault"
NEXUS_API_URL=$(vault kv get -mount=kvv2 -field=nexus_api_url nexus_cicd)
NEXUS_URL=$(vault kv get -mount=kvv2 -field=nexus_url nexus_cicd)
NEXUS_USER=$(vault kv get -mount=kvv2 -field=nexus_user nexus_cicd)
NEXUS_PASS=$(vault kv get -mount=kvv2 -field=nexus_user_password nexus_cicd)
# OCP_USER=$(vault kv get -mount=kvv2 -field=ocp_user ocp)
# OCP_PASS=$(vault kv get -mount=kvv2 -field=ocp_user_password ocp)
OCP_API=$(vault kv get -mount=kvv2 -field=ocp_server_exprod ocp)
OCP_USER=$(vault kv get -mount=kvv2 -field=ocp_prod_user ocp)
OCP_PASS=$(vault kv get -mount=kvv2 -field=ocp_prod_password ocp)
