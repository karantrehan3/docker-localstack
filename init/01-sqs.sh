#!/bin/bash
# SQS_QUEUES: comma-separated queue names. A name ending in .fifo becomes a FIFO queue.
. /etc/localstack/init/ready.d/lib/helpers

for queue in $(items "${SQS_QUEUES:-}"); do
  if [[ "$queue" == *.fifo ]]; then
    awslocal sqs create-queue --queue-name "$queue" --attributes FifoQueue=true >/dev/null
  else
    awslocal sqs create-queue --queue-name "$queue" >/dev/null
  fi
  echo "++ SQS queue ready: $queue"
done
