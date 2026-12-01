# Changelog

Append-only. Read the sections after your pinned version before moving the pin.

## v0.1.0

- Agent rules, tool access levels, and policies.
- Skills for issues, PRs, CI, review, migrations, upgrades, design, incidents, onboarding, and package docs.
- Language standards for Go, TypeScript, React, Next.js, SQL, and Terraform.
- Project templates with layouts, justfiles, pattern skills, and package docs.
- Least-privilege IAM policies for AWS, GCP, Azure, and Cloudflare.
- `just` recipes: new, onboard, verify, doctor, pending, install, pin, uninstall, release, validate.
- `code-review-surface` skill: a read-only, per-package HTML review board for PRs.
- Templates ship linter configs (golangci-lint, go-arch-lint, ESLint, Squawk, TFLint), a pre-commit hook, and working Vite and Next.js configs.
- Migration timeouts are set on the migration connection, not inside files.

## Unreleased

- `nextjs`, `react-vite` and `ddd-golang` templates run out of the box: working starter code, a sample test, and `just dev` honouring `PORT` and `HOST` (for remote dev machines).
- Next.js and Vite dev servers accept extra host names from `DEV_ALLOWED_HOSTS` (e.g. `devbox,*.devbox`).
- Terraform and migration lint steps run only when the project has `.tf` or migration files; `just up` says so when there are no local services yet.
- `ddd-golang`: `just lint` passes on a fresh copy; `main` logged its exit error without a context, which sloglint rejects.
- Compose examples in every template restart local services after a reboot (`restart: unless-stopped`) until `just down`.
- `python-fastapi` template: FastAPI on uv and Python 3.13 with Ruff, strict mypy, pytest with coverage, JSON logs, `GET /healthz`, a multi-stage non-root Dockerfile, and the `fastapi-patterns` skill. The import package is always `app`; only the project name changes.
- Python standard (`standards/python.md`). `policies/code.md` lists every standard.
- `just doctor` checks for uv in projects with a `pyproject.toml`.
- Each project's local services run as their own compose project, named after the project folder, so two projects' `just up` no longer share containers or data.
- `nextjs` and `react-vite`: Vitest skips the `.adlc` link, so `just test` (and the pre-commit hook) no longer runs ADLC's own template tests and fails.
- `event-driven-golang`: `just setup` and `just lint` pass on a fresh copy. Terraform and migration steps run only when there are `.tf` or migration files, as in the other templates, and both commands have package comments.
- Every template ships CI for both code hosts: `.github/workflows/ci.yml` (GitHub Actions) and `.gitlab/ci.yml` (GitLab CI) run `just setup`, `just lint` and `just test` for merge requests, pull requests and `main`, with the same pinned tool versions. Before, the GitLab files had no jobs and included empty files, which GitLab rejects, so no pipeline could start.
- `open-pr`, `address-review` and `debug-ci` work on GitHub and GitLab, with the `gh` and `glab` command for each step. `policies/code-host.md` finds the code host from the host name in `origin` (github.com, gitlab.com, or self-hosted `gitlab.<domain>`; anything else, ask) and no longer asks which code host the team uses. `policies/ci-cd.md` no longer asks which CI system: it is the code host's, and a project with both CI files keeps them running the same checks.
- `just doctor` checks `gh` or `glab` by the code host in `origin`, and that it is signed in to that host. Before, it wanted `glab` whenever the project had a `.gitlab-ci.yml`, even on GitHub.
- `infra/modules/fargate-preview`: one deploy preview, a container on ECS Fargate in a devbox's agents' VPC with a public address only the devbox may reach (no load balancer: nothing is billed by the hour once it is gone). `iam/aws/preview-teardown.json`: the host's identity that removes previews, and only them (services and security groups tagged with the devbox and a `caves:preview`, images in the previews repository).
