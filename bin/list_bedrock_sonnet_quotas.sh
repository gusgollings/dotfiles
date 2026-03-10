#!/bin/zsh

aws-sso-profile () {
	local _args=${AWS_SSO_HELPER_ARGS:- -L error}
	if [ -n "$AWS_PROFILE" ]
	then
		echo "Unable to assume a role while AWS_PROFILE is set"
		return 1
	fi
	eval $(/opt/homebrew/bin/aws-sso ${=_args} eval -p "$1")
	if [ "$AWS_SSO_PROFILE" != "$1" ]
	then
		return 1
	fi
}

accounts=(Audit Central Staging Master Prod LogArchive)

for account in "${accounts[@]}"; do
  echo "Processing account: $account"
  
  aws-sso-profile "${account}:AWSAdministratorAccess"
  
  aws service-quotas list-service-quotas --service-code bedrock \
    --query "Quotas[?QuotaCode=='L-79E773B3' || QuotaCode=='L-AD41C330'].[QuotaName, Value]" \
    --output table
  
  echo "-----------------------------------------"
done
