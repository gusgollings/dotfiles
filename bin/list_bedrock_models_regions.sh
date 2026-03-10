#!/bin/bash

regions=("us-east-2" "ap-southeast-2" "ap-southeast-4")

for region in "${regions[@]}"; do
  echo "-------------------------------------"
  echo "Listing models for region: $region"
  aws bedrock list-foundation-models --region "$region" \
  --query "modelSummaries[*].[modelId, modelName, providerName, modelLifecycle.status]" \
  --output table
  echo "-------------------------------------"
done