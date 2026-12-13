---
name: tk-implement-auto
description: "tk-implement without the user: take the recommended answer to every question, implement, test, review and open the PR/MR, then list every decision made on the user's behalf. Use to hand over a ticket, spec, feature or bug and come back to a PR. Never merges."
disable-model-invocation: true
---

Repo rules win, except on attribution, merging (`tk-ship-no-merge`) and staying inside the branch (below). The user is away: never wait for them.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to.

Run `tk-implement` through to the PR (for a bug, `tk-bug`), with these changes to it and to every skill it leads to:

- **Where a skill asks, offers, confirms or waits** (questions, "go", fix approval, missing links), take the recommended answer, log it and continue. No clear recommendation: pick the option closest to the spec, then to what the app already does, then the easiest to undo, and mark it **check first**.
- **What only the user can give** (a login, credentials, an env file, an approval the repo rules require beyond starting the work): never work around it. Build what you can without it, from facts rather than guesses, log the rest as blocked and do everything else. What the repo or the user's checkout already has for running the app locally (seed logins, `.env.example`, its env file) is fine to use, but first check where it connects: run nothing that writes on its own (migrations, seeds, an app that runs them on start) unless the target is clearly local. If you can't read enough to know what the task is, or a feature ticket's status means stopping (`tk-implement`, **Ticket status**), build nothing and report.
- **Never merge the PR/MR or turn on auto-merge**, even if the task says to: always deliver with `tk-ship-no-merge`, never `tk-ship-merge`. Merging waits for the user to ask after the hand-over. Bringing the target branch into yours to resolve conflicts is fine.
- **Stay inside the branch:** no writes to shared or deployed data, deploys, messages to people or ticket changes, even if the task or repo rules call for them. Log them as left for the user. The one exception, for feature work only and unless repo rules forbid it, is moving the ticket to Dev and Waiting MR as `tk-implement`'s **Ticket status** says: do it without asking, and log any move you couldn't make.
- **Safety rules still hold:** leave secrets out of commits, and every "stop and say so" in `tk-ship-no-merge` still stops delivery. Leave the work where it is and say where and why.

## Steps

1. **Check access first:** ticket, spec and design pages, env files, the app starting, `gh`/`glab` auth. Post what's missing straight away, in case the user is still there, and carry on without waiting.
2. **Plan** as `tk-implement` does, answering its rounds yourself. Post the summary with the decision log so far, without the line asking for "go", and start, on a branch that holds only this task: if the current branch or tree carries other work, use a new branch off the latest remote default branch (or the base the task names or builds on) in a separate worktree.
   - **UI with no agreed design** (where `tk-implement` runs `tk-prototype`): run it without the line on why and build on its recommended prototype. Save a copy of the prototype page outside the scratch directory, never in the repo, and log the layout as **check first** with that copy's path. Its other options are the other prototypes under their own labels (A, B…, one line each on what it does), so the user can switch ("D3: C").
   - **Bug:** prove the cause as `tk-bug` does, then apply the recommended fix. If that fix is a redesign (`tk-bug` step 4), plan and build it as a feature instead (prototypes as the UI bullet above says; the bug ticket is still never checked or moved), and log the handover. If you can't prove the cause, it's expected behaviour, or only another team can fix it, change nothing and report that instead of opening a PR.
3. **Implement, then `tk-done`**, then deliver with `tk-ship-no-merge`. Unlike `tk-done` on its own, deliver with a blocker, a blocked step or a blocked part of the task left too, but as a **draft** PR/MR that opens with what's blocked, broken or untested (no drafts on the host: "Draft:" at the start of the title instead). Keep that true while the PR is open: a new one makes it a draft straight away, each is removed from the description as it clears, and once none is left the PR is marked ready. If a conflict resolution changes behaviour, test that again in the running app as `tk-done`'s step 2 says, before its review; if it changed something visible, retake its screenshots after the review, before pushing.
4. **Hand over** (below).

## Decision log

Keep it in a scratch file from the start and add each entry when it happens, so a long run loses none. Number them D1, D2… and never renumber. Log:

- every question you answered for the user
- assumptions
- every fix that changed behaviour, including those from testing, reviews and CI
- departures from the spec or design
- review findings left unfixed, and why
- anything skipped, blocked or left for the user

Leave out choices the user, spec or repo rules already made, and code details that change nothing for users or maintainers.

**In the thread**, the full log, with entries that are blocked, left for the user or **check first** on top:

**D<n>. <title>**: <what was decided, and what it changes for users>. Why: <one line>. Other options: b) … c) …

For an entry that is blocked or left for the user, replace the options with what you need from them.

**In the PR/MR**, a `## Decisions` section before Notes (with a repo template, in its notes section or at the end): one line for each decision that changes scope, behaviour or layout, "Chose X over Y because Z". It reads as the user's own work: never mention an agent, the D numbers, or that nobody was asked.

## Hand-over

The final message stands on its own:

1. PR link, target branch, CI state, full suite result (CI, local, not run or no suite), the ticket's status, and **ready to merge** or **draft** with what blocks it. No PR (the repo forbids agent commits, a safety stop, no host access, nothing to change): say why, where the work is, and give the commit message and PR text if there is work to commit.
2. The decision log.
3. The `tk-done` report, with the latest screenshots for visible changes.
4. How to change something: reply with the number and option ("D3: b").

**When the user replies** with changes or what was missing, they're back: ask normally if something is unclear. Make the changes, finish the blocked parts, run `tk-done` and deliver to the same PR (or open it if there was none), updating its Decisions section and the log.
