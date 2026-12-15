# gh-achievements

A [GitHub CLI](https://cli.github.com) extension that shows the GitHub achievements a user has earned, how close they are to the next tier, and how to earn the ones they're missing.

```bash
gh extension install johnrayportuguez/gh-achievements
gh achievements            # your own achievements
gh achievements octocat    # someone else's
gh achievements --json     # machine-readable output
```

The JSON output works well in scripts, for example to show your next Pull Shark goal:

```bash
gh achievements --json | jq -r '.achievements[] | select(.name == "Pull Shark") | "\(.count)/\(.next_tier_at)"'
```

```
Achievements for octocat

  ✓ Pull Shark x2            73/128 merged pull requests for the next tier
  · Galaxy Brain             0/2 accepted Discussion answers for the next tier. Answer questions in GitHub Discussions; ...
  ✓ Starstruck x4            max tier reached
  ✓ Quickdraw                earned
  · YOLO                     Merge a pull request without a review.
```
