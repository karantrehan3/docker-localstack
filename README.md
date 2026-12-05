# [Docker LocalStack](https://karantrehan3.github.io/docker-localstack/)

Run S3, SQS, SNS, DynamoDB and Secrets Manager on your laptop with [LocalStack](https://docs.localstack.cloud/), and have your buckets, queues, topics, tables and secrets created automatically on startup. Everything is configured in one `.env` file.

## Quick start

1. Install Docker: [Mac](https://docs.docker.com/desktop/install/mac-install/), [Windows](https://docs.docker.com/desktop/install/windows-install/) or [Linux](https://docs.docker.com/desktop/install/linux-install/) (on Linux, also the [Compose plugin](https://docs.docker.com/compose/install/linux/)). Check with `docker compose version`.
2. Clone this repository and copy the example config:

   ```bash
   cp env.example .env
   ```

3. Edit the lists in `.env`, then start it:

   ```bash
   docker compose up -d --wait
   ```

   `--wait` returns once the container is healthy, which is after every resource has been created.

## Configuring resources

Every list is comma-separated. Leave a list empty to skip it.

| Variable            | Format                                                                      | Example                              |
| ------------------- | --------------------------------------------------------------------------- | ------------------------------------ |
| `S3_BUCKETS`        | bucket names                                                                | `uploads,reports`                    |
| `SQS_QUEUES`        | queue names; a `.fifo` suffix makes a FIFO queue                            | `orders,orders-dlq,events.fifo`      |
| `SNS_TOPICS`        | topic names                                                                 | `order-events`                       |
| `SNS_SUBSCRIPTIONS` | `topic:queue`; the queue must be in `SQS_QUEUES`                            | `order-events:orders`                |
| `DYNAMODB_TABLES`   | `name:partitionKey` or `name:partitionKey:sortKey` (string keys, on-demand) | `users:id,sessions:userId:createdAt` |
| `SECRETS`           | `name=value`, local placeholders only                                       | `app/db-password=localpass`          |
| `SERVICES`          | LocalStack services to start                                                | `s3,sqs,sns,dynamodb,secretsmanager` |

SNS subscriptions use raw message delivery, so a queue receives exactly what was published.

## Using it

Point the AWS CLI or any SDK at `http://localhost:4566` with any credentials (LocalStack accepts `test` / `test`) and region `us-east-1`:

```bash
aws --endpoint-url=http://localhost:4566 s3 ls
docker exec localstack awslocal sqs list-queues   # awslocal is pre-installed in the container
```

```js
// Node, AWS SDK v3
import { S3Client, ListBucketsCommand } from "@aws-sdk/client-s3";
const s3 = new S3Client({
  endpoint: "http://localhost:4566",
  region: "us-east-1",
  forcePathStyle: true,
});
console.log(await s3.send(new ListBucketsCommand({})));
```

## Which LocalStack image

Since March 2026, LocalStack ships one image that needs a free account and an auth token; started without one, it exits with "License activation failed".

- **Default: `localstack/localstack:4.14.0`.** The last free Community image. It runs with no account but no longer receives updates.
- **Current image:** create a free account at [app.localstack.cloud](https://app.localstack.cloud), then set both in `.env`:

  ```env
  LOCALSTACK_IMAGE=localstack/localstack:2026.11.2
  LOCALSTACK_AUTH_TOKEN=your-auth-token
  ```

## How it works

```
docker-compose.yml   pulls the pinned image, binds 4566 to 127.0.0.1, mounts init/ and a state volume
env.example          the resource lists; copy it to .env
init/01-sqs.sh       ┐
init/02-s3.sh        │ mounted into /etc/localstack/init/ready.d, which LocalStack runs
init/03-sns.sh       │ in name order once its services are ready. Each script checks
init/04-dynamodb.sh  │ before it creates, so restarts are safe.
init/05-secretsmanager.sh ┘
init/lib/helpers     shared shell helpers (no .sh extension, so LocalStack doesn't run it)
```

The healthcheck reads LocalStack's `/_localstack/init/ready` endpoint, so the container only reports healthy after the scripts finish. Resources are recreated on every start, since persistence is not part of the free image.

To add another kind of resource, drop a new executable `init/06-something.sh` next to the others.

For any queries, please create an issue in the repository.
