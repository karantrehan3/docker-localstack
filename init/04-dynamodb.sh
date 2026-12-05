#!/bin/bash
# DYNAMODB_TABLES: comma-separated name:partitionKey or name:partitionKey:sortKey.
# Keys are strings; tables are on-demand (pay per request).
. /etc/localstack/init/ready.d/lib/helpers

for spec in $(items "${DYNAMODB_TABLES:-}"); do
  IFS=':' read -r table pk sk <<<"$spec"
  if [ -z "$pk" ]; then
    echo "!! DynamoDB table $table needs a partition key, as $table:id" >&2
    continue
  fi
  attrs="AttributeName=$pk,AttributeType=S"
  keys="AttributeName=$pk,KeyType=HASH"
  if [ -n "$sk" ]; then
    attrs="$attrs AttributeName=$sk,AttributeType=S"
    keys="$keys AttributeName=$sk,KeyType=RANGE"
  fi
  if ! awslocal dynamodb describe-table --table-name "$table" >/dev/null 2>&1; then
    # shellcheck disable=SC2086
    awslocal dynamodb create-table --table-name "$table" --billing-mode PAY_PER_REQUEST \
      --attribute-definitions $attrs --key-schema $keys >/dev/null
  fi
  echo "++ DynamoDB table ready: $table"
done
