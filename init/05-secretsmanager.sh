#!/bin/bash
# SECRETS: comma-separated name=value pairs. Local values only, never real credentials.
. /etc/localstack/init/ready.d/lib/helpers

for pair in $(items "${SECRETS:-}"); do
  name="${pair%%=*}"
  value="${pair#*=}"
  if awslocal secretsmanager describe-secret --secret-id "$name" >/dev/null 2>&1; then
    awslocal secretsmanager put-secret-value --secret-id "$name" --secret-string "$value" >/dev/null
  else
    awslocal secretsmanager create-secret --name "$name" --secret-string "$value" >/dev/null
  fi
  echo "++ Secret ready: $name"
done
