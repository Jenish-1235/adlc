# fargate-preview

One deploy preview: a container on ECS Fargate in a devbox's agents' VPC,
reachable only from the devbox, which proxies it on the tailnet as
`https://preview-<name>.devbox`. Caves deploys one per agent branch (and so
per pull or merge request) and removes it when the request is closed or
merged.

## What it makes

| Resource | Name | Cost |
|---|---|---|
| Security group: the port, from `allowed_cidr` only | `<prefix>-preview-<name>` | free |
| Task definition (Linux, x86, `cpu`/`memory`) | `<prefix>-preview-<name>` | free |
| Service: one task, public IPv4, no load balancer | `preview-<name>` | the task, while it runs |

Every resource carries `caves:devbox` (from the VPC), `caves:preview = <name>`
and `tags`. What it uses is the devbox's, made once with it (dsbox
`infra/previews.tf`): the cluster `<prefix>-previews`, the image repository
`<prefix>-previews`, the log group `/<prefix>/previews` and the task role
`agent-sandbox/<prefix>-preview-task`.

### Why no load balancer

An Application Load Balancer costs about $17 a month in `ap-south-1` while it
exists, plus its public addresses, whether or not a preview runs. Here the
task has a public address that only the devbox may reach, and the devbox's
Caddy proxies it on the tailnet, as it does every `.devbox` link: no
preview, no cost.

### Cost, while one preview runs (estimate, `ap-south-1`, December 2026)

| | Per hour | Per 30 days |
|---|---|---|
| Fargate, 0.25 vCPU ($0.04256 per vCPU-hour) | $0.01064 | $7.66 |
| Fargate, 0.5 GB ($0.004655 per GB-hour) | $0.00233 | $1.68 |
| Its public IPv4 address | $0.005 | $3.60 |
| **Total** | **$0.018** | **$12.94** |

Plus logs ($0.50 per GB ingested, kept 3 days) and the image ($0.10 per
GB-month until it is removed). With no preview running, nothing is billed
by the hour.

## Who may do what

- Applying needs ADLC's `write-no-delete` (the agents' sandbox role): it
  creates and changes. A changed task definition leaves the old revision
  registered (`skip_destroy`), since that role cannot deregister.
- Removing needs `iam/aws/preview-teardown.json`: it stops and removes only
  services and security groups tagged with this devbox and a `caves:preview`,
  in the agents' VPC.

## Use

```hcl
module "preview" {
  source       = "<adlc>/infra/modules/fargate-preview"
  prefix       = "devbox-ana-agent"
  name         = "1a2b3c4d"
  image        = "<account>.dkr.ecr.ap-south-1.amazonaws.com/devbox-ana-agent-previews@sha256:…"
  port         = 8000
  allowed_cidr = "203.0.113.7/32"
  environment  = { PORT = "8000" }
  tags         = { "caves:agent" = "1a2b3c4d", "caves:owner" = "ana" }
}
```

The running task's public address is on its network interface:
`aws ecs list-tasks --cluster <cluster> --service-name <service>`, then
`describe-tasks` and `ec2 describe-network-interfaces`.
