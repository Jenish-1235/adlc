---
name: address-review
description: Work through review comments on a PR (merge request on GitLab) by pushing fixes, replying, and resolving threads. Use when a PR or MR has review comments or the user asks to address, handle, or respond to review feedback.
---

# Address review comments

Find the code host as `.adlc/policies/code-host.md` describes, and use its commands from [Commands](#commands).

1. Move the issue to In Progress.
2. Fetch every unresolved review thread on the PR.
3. For each thread:
   - **Valid:** fix it and commit.
   - **Disagree or unclear:** reply with your reasoning or question. Leave the thread open.
4. Push.
5. For each fixed thread, reply with what changed and the commit, then resolve it.
6. Watch CI until it finishes. When CI passes, move the issue to In Review.

## Commands

### GitHub

Unresolved threads, each with its `id`:

```sh
gh api graphql -F owner='{owner}' -F repo='{repo}' -F pr="$(gh pr view --json number --jq .number)" -f query='
  query($owner: String!, $repo: String!, $pr: Int!) {
    repository(owner: $owner, name: $repo) {
      pullRequest(number: $pr) {
        reviewThreads(first: 100) {
          nodes { id isResolved path line comments(first: 50) { nodes { author { login } body } } }
        }
      }
    }
  }' --jq '.data.repository.pullRequest.reviewThreads.nodes[] | select(.isResolved | not)'
```

Reply to a thread:

```sh
gh api graphql -f id='<thread id>' -f body='<reply>' -f query='
  mutation($id: ID!, $body: String!) {
    addPullRequestReviewThreadReply(input: {pullRequestReviewThreadId: $id, body: $body}) { comment { url } }
  }'
```

Resolve a thread:

```sh
gh api graphql -f id='<thread id>' -f query='
  mutation($id: ID!) { resolveReviewThread(input: {threadId: $id}) { thread { isResolved } } }'
```

Watch CI: `gh pr checks --watch`

### GitLab

Unresolved threads, each with its `id`:

```sh
glab api "projects/:id/merge_requests/$(glab mr view -F json --jq .iid)/discussions" --paginate --output ndjson |
  jq 'select(.notes[0].resolvable and (.notes[0].resolved | not))
      | {id, path: .notes[0].position.new_path, line: .notes[0].position.new_line,
         notes: [.notes[] | {author: .author.username, body}]}'
```

Reply to a thread:

```sh
glab api -X POST "projects/:id/merge_requests/$(glab mr view -F json --jq .iid)/discussions/<thread id>/notes" -f body='<reply>'
```

Resolve a thread:

```sh
glab api -X PUT "projects/:id/merge_requests/$(glab mr view -F json --jq .iid)/discussions/<thread id>" -f resolved=true
```

Watch CI: `glab ci status --live`
