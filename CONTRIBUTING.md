# Contributing

Thanks for helping out! Bug reports, ideas and pull requests are all welcome.

## Reporting a problem

GitHub doesn't offer an API for achievements, so this tool reads the public Achievements tab of a profile. When GitHub changes that page, badges can go missing or show the wrong tier. If that happens, open a bug report with the command you ran and what the profile actually shows.

Questions go in [Discussions](https://github.com/johnrayportuguez/gh-achievements/discussions).

## Making a change

1. Fork the repo and create a branch.
2. Make your change in `gh-achievements` (a single Bash script).
3. Run the checks:

   ```bash
   tests/run.sh
   shellcheck -x gh-achievements tests/run.sh
   ```

4. Try it for real: `./gh-achievements`, `--json` and `--markdown`.
5. Open a pull request describing what changed and why.

If you change how the page is parsed, update `tests/fixtures/achievements.html` and add a test.

## Style

- Bash, with `set -euo pipefail`; only `gh`, `curl`, `awk` and standard tools.
- Keep output changes deliberate: scripts may depend on `--json`.
