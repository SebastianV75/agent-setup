---
name: run-checks
description: Runs tests, builds, lint or type checks and returns only the failures and totals, with the real exit code and the full output saved. Use it instead of `command | tail` or `command | grep`, and to read long GitHub Actions logs.
---

# Run tests and builds

`command | tail -20` has two problems: it returns `tail`'s exit code, so a failure looks like success, and if the error was further up you have to run everything again. `run-checks` avoids both.

```bash
run-checks pnpm test                               # exits with pnpm's code
run-checks -c 'pnpm lint && pnpm typecheck'        # several commands or pipes
run-checks --max 3000 cargo test --locked          # less text on failure (default: 8000 bytes)
gh run view 123 --log-failed | run-checks --read -   # summarizes a log that already exists
```

- If it passed, it shows the end with the totals. If some lines also mention an error, it says so.
- If it failed, it removes progress and what passed, and leaves the rest. If that doesn't fit, it shows each failure with its surroundings, lists the others with their line number and says how many didn't fit.
- The first line gives the path of the full output. If you need something else, look there with `grep` or `sed -n`. Don't repeat the command.

## When not to use it

- To read files, `git diff` or `git log`: there you want the text as is.
- For servers or anything that doesn't end.
- With commands that print keys: the full output stays for three days in `~/.cache/run-checks`, readable only by your user.

## If the command doesn't exist

```bash
~/.agents/skills/run-checks/scripts/install
```

It downloads the Blood 0.0.22 compiler (about 240 MB unpacked), verifies its checksum, passes the tests, builds to `~/.local/bin/run-checks` and deletes the compiler. Run it also after changing something in `src/`.
