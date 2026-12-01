# CI/CD

- CI runs on the code host: GitHub Actions on GitHub (`.github/workflows/`), GitLab CI on GitLab (`.gitlab-ci.yml`). The [code host policy](code-host.md) says how to tell which one a project uses.
- If a project has both, they run the same checks, so change both together. Editing pipeline config is Gated.
- {{ask: Which environments does the team deploy to, from least to most critical, e.g. preview, staging, production? Replace this line with "Environments: <list>."}}
- After every push to a PR, watch its CI until it finishes: `gh pr checks --watch` on GitHub, `glab ci status --live` on GitLab. If a check fails, use the `debug-ci` skill.
