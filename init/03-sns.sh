#!/bin/bash
# SNS_TOPICS: comma-separated topic names.
# SNS_SUBSCRIPTIONS: comma-separated topic:queue pairs; each queue gets every message
# published to the topic. Queues must be listed in SQS_QUEUES.
. /etc/localstack/init/ready.d/lib/helpers

for topic in $(items "${SNS_TOPICS:-}"); do
  awslocal sns create-topic --name "$topic" >/dev/null
  echo "++ SNS topic ready: $topic"
done

for pair in $(items "${SNS_SUBSCRIPTIONS:-}"); do
  topic="${pair%%:*}"
  queue="${pair#*:}"
  topic_arn="arn:aws:sns:$(region):$(account_id):$topic"
  queue_arn="arn:aws:sqs:$(region):$(account_id):$queue"
  awslocal sns subscribe --topic-arn "$topic_arn" --protocol sqs \
    --notification-endpoint "$queue_arn" --attributes RawMessageDelivery=true >/dev/null
  echo "++ SNS subscription ready: $topic -> $queue"
done
