# gh-achievements

A [GitHub CLI](https://cli.github.com) extension that shows the GitHub achievements a user has earned, how close they are to the next tier, and how to earn the ones they're missing.

GitHub's profile only shows the badges you already have. This tells you what's next.

## Install

```bash
gh extension install johnrayportuguez/gh-achievements
```

Needs `gh` (signed in), `curl` and `awk`.

## Usage

```bash
gh achievements            # your own achievements
gh achievements octocat    # someone else's
gh achievements --json     # machine-readable output
gh achievements --markdown # Markdown table for a profile README
```

In a terminal, earned badges are shown in green. Color is turned off when the output is piped, with `--no-color`, or when `NO_COLOR` is set.

```
Achievements for octocat

  ✓ Pull Shark x2            73/128 merged pull requests for the next tier
  · Galaxy Brain             0/2 accepted Discussion answers for the next tier. Answer questions in GitHub Discussions; ...
  ✓ Starstruck x4            max tier reached
  ✓ Quickdraw                earned
  · YOLO                     Merge a pull request without a review.
```

The JSON output works well in scripts, for example to show your next Pull Shark goal:

```bash
gh achievements --json | jq -r '.achievements[] | select(.name == "Pull Shark") | "\(.count)/\(.next_tier_at)"'
```

## Show your progress on your profile

Add these two lines to the README of your profile repo (the repo named after your username):

```html
<!-- achievements:start -->
<!-- achievements:end -->
```

Then add `.github/workflows/achievements.yml` to the same repo. It refreshes the table every day:

```yaml
name: Update achievements
on:
  schedule:
    - cron: "0 6 * * *"
  workflow_dispatch:

permissions:
  contents: write

jobs:
  update:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Render achievements
        env:
          GH_TOKEN: ${{ github.token }}
        run: |
          gh extension install johnrayportuguez/gh-achievements
          gh achievements "${{ github.repository_owner }}" --markdown > /tmp/achievements.md
          awk 'FNR==NR { block = block $0 "\n"; next }
            /<!-- achievements:start -->/ { print; printf "%s", block; skip = 1; next }
            /<!-- achievements:end -->/ { skip = 0 }
            !skip' /tmp/achievements.md README.md > /tmp/README.md
          mv /tmp/README.md README.md
      - name: Commit if changed
        run: |
          git diff --quiet && exit 0
          git config user.name "github-actions[bot]"
          git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
          git commit -am "Update achievements"
          git push
```

The username is passed explicitly because the workflow's token can't look up "the signed-in user".

## Tiers

| Achievement | How to earn it | Tiers |
|---|---|---|
| Pull Shark | Merged pull requests | 2, 16, 128, 1024 |
| Pair Extraordinaire | Merged PRs with a co-author | 1, 10, 24, 48 |
| Galaxy Brain | Accepted answers in Discussions | 2, 8, 16, 32 |
| Starstruck | Stars on one of your repos | 16, 128, 512, 4096 |
| Quickdraw | Close an issue or PR within 5 minutes of opening it | once |
| YOLO | Merge a PR without a review | once |
| Public Sponsor | Sponsor someone through GitHub Sponsors | once |

## How it works

- **Earned badges and tiers** come from the user's public achievements page, because GitHub has no API for them. If GitHub changes that page, this part may break; please open an issue.
- **Progress counts** come from the GitHub API and are approximate: merged PRs from search, accepted answers from GraphQL, and the most-starred repo the user owns. Co-authored PRs can't be counted through the API, so Pair Extraordinaire only shows its next threshold.
- GitHub can take a while to award a badge, so a count can pass a threshold before the badge appears.
- Users who hide achievements in their profile settings show none.

## Development

Run the offline tests (no network needed):

```bash
tests/run.sh
```

CI runs them along with ShellCheck on every pull request. See [CONTRIBUTING.md](CONTRIBUTING.md) to get started.

## License

MIT
