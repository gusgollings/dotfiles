#!/usr/bin/env bash
#
# list_bedrock_models_local.sh
#
# List Bedrock foundation models whose inference fleet
# truly lives in the same Region (defaults to ap-southeast-2).
#
# Requires: AWS CLI v2.13+  &  jq
#
# Usage:  ./list_bedrock_models_local.sh            # Sydney
#         AWS_REGION=us-east-2 ./list_bedrock_models_local.sh
#
set -euo pipefail
REGION="${AWS_REGION:-ap-southeast-2}"

echo "🔍  Discovering Bedrock models served **locally** in $REGION …" >&2

# Header
printf "\n%-60s  %-24s  %s\n" "MODEL_ID" "PROVIDER" "MODEL_NAME"
printf "%-60s  %-24s  %s\n" "---------" "--------" "----------"

# 1. list every model ID visible in this control-plane Region
aws bedrock list-foundation-models \
     --region "$REGION" \
     --query 'modelSummaries[*].modelId' \
     --output text | tr '\t' '\n' |

while read -r mid; do
  # 2. look up the model’s details (one lightweight API call)
  read -r arn provider name <<<"$(
      aws bedrock get-foundation-model \
           --region "$REGION" \
           --model-identifier "$mid" \
           --query 'modelDetails.[modelArn,providerName,modelName]' \
           --output text 2>/dev/null || echo ""
  )" || true   # swallow ‘access denied’ on private models

  [[ -z "$arn" ]] && continue           # skip if we couldn’t fetch it

  arn_region=$(cut -d: -f4 <<<"$arn")   # 3. parse the ARN’s Region segment

  # 4. keep only models whose fleet lives in the same Region
  if [[ "$arn_region" == "$REGION" ]]; then
    printf "%-60s  %-24s  %s\n" "$mid" "$provider" "$name"
  fi
done