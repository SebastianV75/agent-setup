# agent-setup

How I run coding agents on my own projects. One set of rules and skills, shared by every agent I use, and a small hierarchy of long-lived threads that hand out work and check it.

The structure owes a lot to [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan. This is my version of it, with what I actually use. See [CREDITS.md](CREDITS.md).

This is a sanitized copy of a private setup. Project, machine and account names are replaced with placeholders (`review-app`, `notes-app`, `shop-app`, `desktop`, `laptop`, `build-box`).

## How work flows

```mermaid
flowchart TD
    me([Me]) <--> chief[Chief thread<br/>routes requests, brings back decisions]
    ideas([Ideas from outside]) --> mailbox[Mailbox thread<br/>discards, assigns or asks me]
    mailbox <--> me
    mailbox --> ca
    chief --> ca[Captain: review-app]
    chief --> cn[Captain: notes-app]
    chief --> cs[Captain: shop-app]
    ca --> w1[Work thread<br/>own worktree and branch]
    ca --> w2[Work thread]
    w1 --> pr[PR]
    pr --> rv[Review by an agent<br/>that did not write it]
    rv --> dev[Integration branch]
    dev -->|only with my OK| prod[Production or release]
```

- **Chief**: my main contact. It does not write project code.
- **Captain**: one permanent thread per project. It picks one job, assigns it, reads the diff and repeats the main check before merging.
- **Work thread**: one job, one worktree, one PR.

The threads run in T3 Code. The full rules are in [rules/CAPTAIN-RULES.md](rules/CAPTAIN-RULES.md).

## What I care about

- **Evidence over claims.** Nothing is done until it ran and someone looked at the result in the real app.
- **Exit codes are not optional.** `command | tail` turns a failure into a success, so agents use `run-checks`.
- **Repeated mistakes become checks.** A script or a test first, a rule in a prompt only when that is not possible.
- **Irreversible actions stay with me.** Production, releases, deleting data, spending money and writing to people.
- **Models by job.** A cheaper model for clear tasks, a stronger one for data, permissions, money and unknown bugs.

## A day with it

1. I ask the chief for something, in one sentence.
2. The captain checks that the problem is still real and writes a self-contained assignment: goal, context, limits, how to check it, what done means.
3. The work thread reproduces, fixes, proves it and opens the PR ([repo-workflow](skills/repo-workflow/SKILL.md)).
4. A review checks it, the captain repeats the main test and merges into the integration branch.
5. Every night the complaints agents filed about broken tooling are grouped and fixed. Every week repeated errors become a script or a test.

## What is here

| Path | What it is |
| --- | --- |
| [rules/AGENTS.md](rules/AGENTS.md) | Global rules every agent loads |
| [rules/CAPTAIN-RULES.md](rules/CAPTAIN-RULES.md) | Chief, captain and work thread rules |
| [skills/repo-workflow](skills/repo-workflow) | Bugs, features, investigation, PRs, handing off work, with its scripts |
| [skills/run-checks](skills/run-checks) | Runs tests and builds, returns failures and the real exit code |
| [skills/search-history](skills/search-history) | Searches past agent conversations on this machine |
| [skills/maintain-verify](skills/maintain-verify) | Monthly check that each project's verification guide is still true |
| [skills/](skills) | Also the pstack and Cursor skills I use, listed in CREDITS.md |
| [bin/heavy](bin/heavy) | Queues heavy builds and sends them to another machine when this one is full |
| [bin/no-foreground-wait](bin/no-foreground-wait) | Hook that stops an agent from sleeping in the foreground |
| [bin/scratch-clean](bin/scratch-clean) | Lists and safely removes leftover build folders |
| [link.sh](link.sh) | Links the same rules and skills into Claude Code, Codex, OpenCode, Antigravity and Grok Build |

`AGENTS.md` mentions some skills that are not here because other people wrote them (interface design, for example) or because they are tied to my machines.

## Using it

This is a reference, not an installer. Read it and take the parts you want. `link.sh` replaces your global agent files (it moves the old ones to a backup folder), so read it before running it. `heavy` expects your own host names at the top of the file. `run-checks` and `search-history` are written in [Blood](https://github.com/anomalyco/blood) and build with `scripts/install`.

## License

[MIT](LICENSE) for my own files. Third-party skills keep their authors' licenses, in [LICENSES/](LICENSES).
