# Code host

- Projects live on GitHub or on GitLab. Before your first `gh` or `glab` command in a project, find which one from the host name in `origin`:

  ```sh
  host=$(git config --get remote.origin.url | sed -E 's#^[a-z][a-z0-9+.-]*://##; s#^[^@/]*@##; s#[:/].*##' | tr '[:upper:]' '[:lower:]')
  case "$host" in
    github.com) echo github ;;
    gitlab.com | gitlab.*) echo gitlab ;;
    *) echo unknown ;;
  esac
  ```

  - `github`: use the `gh` CLI.
  - `gitlab`: use the `glab` CLI. This covers gitlab.com and self-hosted GitLab at `gitlab.<domain>`.
  - `unknown`: ask the human which code host the project uses. A host that only contains `github.com`, such as `github.com.example.io`, is not GitHub.
- Skills give the command for each code host. Use only the one for this project's host.
- On GitLab, "PR" in these docs means merge request.
- Never approve a PR, including your own.
- CODEOWNERS assigns reviewers. Never request or remove reviewers yourself.
