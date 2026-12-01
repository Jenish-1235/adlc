---
name: debug-ci
description: Find and fix the cause of a failing CI check, on GitHub Actions or GitLab CI. Use when a pipeline, workflow, job, build, or check fails on a PR, MR, or branch.
---

# Debug CI

Find the code host as `.adlc/policies/code-host.md` describes. Where a step gives two commands, run the one for that code host.

1. Get the failing job's logs. Find the first error, not the last.
   - GitHub: find the failed run with `gh run list --branch "$(git branch --show-current)" --status failure --limit 1`, then print its failed steps with `gh run view <run id> --log-failed`.
   - GitLab: list the pipeline's jobs with `glab ci get --with-job-details`, then print a failed job's log with `glab ci trace <job name or id>`.
2. Reproduce locally with the same command CI runs.
3. Classify the failure:
   - **Your change broke it:** fix the code.
   - **Flaky test:** rerun once. If it fails again, treat it as real.
     - GitHub: `gh run rerun <run id> --failed`
     - GitLab: `glab ci retry <job name or id>`
   - **Environment or config:** report to the human. Editing pipeline config is Gated.
4. Push the fix and watch the checks until they pass:
   - GitHub: `gh pr checks --watch`
   - GitLab: `glab ci status --live`
