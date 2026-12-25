---
name: maintain-verify
description: "Monthly review of the verify-<project> skill: compares it with the code, tries every feature in the real app and fixes what went stale in a single PR. Use it with /maintain-verify or when the captain does the monthly review."
disable-model-invocation: true
---

# Keep verification up to date

Adapted from pstack's `maintain-verification-skill` (Cursor). The verification guide goes stale when the app changes. This reviews every feature on the map, not every sentence.

## Limit

Edit only the `verify-<project>` skill, its files in `features/` and `scripts/verify.sh`. Don't touch the app's code. If the guide describes something the app no longer does, decide which of the two is wrong: if it's the guide, fix it; if it's the app, report it as a defect.

## Steps

1. **Index.** Compare the skill's feature list with the files in `features/`. Note the ones missing, extra or pointing at something that doesn't exist.
2. **Code.** For each feature, read how it works today. Note what no longer matches, with file and line, and a way to check it in the app. Also look at the PRs merged since the last review: there may be a new feature with no guide.
3. **Real app.** Run `scripts/verify.sh doctor` and use every feature at least once, even if the code looks fine. If something fails strangely, repeat `doctor` before going on. Save the evidence before cleaning up.
4. **Commands.** Run every example in the guide and in `--help` exactly as written.
5. **Classify.** Stale guide or insufficient command: fix it and try it again. App defect: it goes in the report, outside the PR.
6. **Close** what you opened.

## Result

Say one of these three:

- **Up to date:** everything was reviewed and nothing needs changing. Don't open a PR.
- **Fixed:** a single PR with the checked fixes. It is merged under the "Merging" conditions of `repo-workflow`.
- **Blocked:** what couldn't be reviewed and what is needed.

List the features reviewed, the ones that couldn't be tried with the reason, and the defects found.
