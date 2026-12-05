#!/bin/bash
# S3_BUCKETS: comma-separated bucket names.
. /etc/localstack/init/ready.d/lib/helpers

for bucket in $(items "${S3_BUCKETS:-}"); do
  awslocal s3api head-bucket --bucket "$bucket" 2>/dev/null || awslocal s3api create-bucket --bucket "$bucket" >/dev/null
  echo "++ S3 bucket ready: $bucket"
done
