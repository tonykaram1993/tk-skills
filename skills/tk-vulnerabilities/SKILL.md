---
name: tk-vulnerabilities
description: "Update dependencies to their latest versions and remove known vulnerabilities, with breaking changes researched and everything tested. Use for 'update packages', 'fix vulnerabilities', audit work in any package manager. Audit-only requests ('what's outdated', 'any vulnerabilities?') get a report and no changes."
disable-model-invocation: true
---

Repo rules win. Never write to shared or deployed data while testing.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

1. **Inventory.** Find every manifest and package manager (workspaces included). Run the audit and the outdated listing; record vulnerabilities by package and severity. **Audit only** (the user asked what's outdated or vulnerable, not to fix it): report that with the step 5 table, available versions in the To column, and stop.
2. **Research** each major upgrade in its official changelog or migration guide (parallel agents when there are many). List the breaking changes that affect this code.
3. **Upgrade** everything to latest, majors included, unless something blocks it (say what and why). Bump outdated runtime pins too: engines, `.nvmrc`, Dockerfile, CI, deploy config. Keep lockfiles consistent; skip releases flagged as broken.
4. **Fix** the code for breaking changes. Run typecheck, lint, tests and build; run the app and smoke-test it.
5. **Report:**

   | Package | From → To | Vulnerability | Severity | Fix |
   |---|---|---|---|---|

   Then totals fixed per severity, anything remaining and why, and deploy settings the user must change.

After an upgrade, `tk-done` and `tk-ship-no-merge`.
