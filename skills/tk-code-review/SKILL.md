---
name: tk-code-review
description: "Review the changes since a fixed point (commit, branch, tag, or merge-base) along three axes: Standards (does the code follow this repo's documented coding standards?), Spec (does the code match what the originating issue/spec asked for?) and Bugs (does the code behave as expected?). By default an Opus 5.5 and a Sol 6.2 reviewer each review all three axes in parallel, and their findings are merged into one table. Use when the user wants to review a branch or a pull/merge request, or asks to \"review since X\"."
---

Three-axis review of the changes since a fixed point.

## Review Axes

- **Standards**: does the code conform to this repo's documented coding standards?
- **Spec**: does the code faithfully implement the originating issue / spec?
- **Bugs**: does the code behave as expected? Are there any unintended behaviors? Are there any bugs?

The reviewers run as **parallel sub-agents** so they don't pollute each other's context, then this skill aggregates their findings. Start every reviewer with a fresh context window, give each the same brief, and never show one reviewer another's findings.

## Review Types

There are three types of reviews:

- **Extreme review**: you spin up three separate agents that each do a full review of all three axes. The first agent should be Opus 5.5 on extra high effort. The second agent should be Sol 6.2 on high effort. The third agent should be Fable 5.2 on high effort. The orchestrating agent (you) coordinates the reviewers and aggregates their findings.
- **Multiple-agent review**: you spin up two separate agents that each do a full review of all three axes. The first agent should be Opus 5.5 on high effort. The second agent should be Sol 6.2 on high effort. The orchestrating agent (you) coordinates the reviewers and aggregates their findings.
- **Single-agent review**: a single Opus 5.5 agent on high effort performs the full review of all three axes.

By default, if the user doesn't specify what type of review to use, opt for the multiple-agent review.

Start every reviewer with T3 `delegate_task`, whichever agent is running this skill:

- Opus 5.5: provider `claude`.
- Fable 5.2: provider `claude`, model `fable`.
- Sol 6.2: provider `codex`, model `gpt-6.2-sol`.

Call `orchestrator_capabilities` first to get the exact model names. If T3, a provider or a model isn't available, stop here, tell the user and ask what to do. Don't switch to another model or tool on your own.
If the specified agent models are outdated, ask the user to update this skill accordingly.

## Process

### 1. Pin the fixed point and check out the code

**Fixed point.** If the review is of a pull/merge request, its target branch is the fixed point. Get the request's source and target branch names from wherever it is hosted, with whatever CLI or connector is available; if you can't, ask the user for them. Use the remote copy of the target branch, `origin/<target-branch>`, not the local branch. Otherwise, whatever the user said is the fixed point (a commit SHA, branch name, tag, `main`, `HEAD~5`, etc.); for a branch name, use its `origin/` copy when one exists. If there is no pull/merge request and the user didn't specify a fixed point, ask for it. Do not continue at all without it.

**Checkout.** You are responsible for checking out the code under review and making sure it is up to date:

1. Run `git fetch origin` so both the code under review and the fixed point are current.
2. Ideally, do the review in a git worktree. If you aren't in one, the current checkout is fine as long as it has no uncommitted changes (`git status --porcelain` prints nothing).
3. Check out the code: the request's source branch, or the branch the user named, with `git checkout <branch>` then `git pull --ff-only`. If the user named neither, review the current branch as it is.

If the checkout has uncommitted changes, or any of these commands fails (checkout conflict, the pull can't fast-forward, etc.), stop the review and tell the user what happened. Do not stash, reset or otherwise touch their changes.

**Diff.** The diff is `git diff <fixed-point>...HEAD` (the three dots diff against the merge-base). List the commits with `git log <fixed-point>..HEAD --oneline`.

Before going further, confirm the fixed point resolves (`git rev-parse --verify <fixed-point>`) and the diff is non-empty. A bad ref or empty diff should fail here, not inside the reviewers.

### 2. Identify the spec source

Look for the originating spec, in this order:

1. If the user has specified a spec file or issue URL, use that.
2. If not, and the review is of a pull/merge request, use the spec or issue linked in its description (issue URL, spec file path, etc.), read with whatever tool can open it.
3. A spec file under `docs/`, `specs/`, or `.scratch/` matching the branch name or feature.
4. If nothing is found, ask the user where the spec is. If they say there isn't one, the reviewers skip the **Spec** axis and report "no spec available".

### 3. Identify the standards sources

Search the repo for every file that documents how code should be written. Each of these must be on the list when it exists (skip any that don't):

- `CODING_STANDARDS.md` and `CONTRIBUTING.md`.
- `CLAUDE.md` and `AGENTS.md`, at the repo root and in every directory the diff touches (and their parents).
- Linter, formatter and type-checker configs (e.g. `.eslintrc*`, `eslint.config.*`, `.prettierrc*`, `biome.json`, `ruff.toml`, `pyproject.toml`, `tsconfig.json`, `.editorconfig`), so reviewers know what tooling already enforces.

On top of whatever the repo documents, the Standards axis always carries the **smell baseline** below: a fixed set of Fowler code smells (_Refactoring_, ch.3) that applies even when a repo documents nothing. Two rules bind it:

- **The repo overrides.** A documented repo standard always wins; where it endorses something the baseline would flag, suppress the smell.
- **Always a judgement call.** Each smell is a labelled heuristic ("possible Feature Envy"), never a hard violation. Like any standard here, skip anything tooling already enforces.

Each smell reads *what it is* → *how to fix*; match it against the diff:

- **Mysterious Name**: a function, variable, or type whose name doesn't reveal what it does or holds. → rename it; if no honest name comes, the design's murky.
- **Duplicated Code**: the same logic shape appears in more than one hunk or file in the change. → extract the shared shape, call it from both.
- **Feature Envy**: a method that reaches into another object's data more than its own. → move the method onto the data it envies.
- **Data Clumps**: the same few fields or params keep travelling together (a type wanting to be born). → bundle them into one type, pass that.
- **Primitive Obsession**: a primitive or string standing in for a domain concept that deserves its own type. → give the concept its own small type.
- **Repeated Switches**: the same `switch`/`if`-cascade on the same type recurs across the change. → replace with polymorphism, or one map both sites share.
- **Shotgun Surgery**: one logical change forces scattered edits across many files in the diff. → gather what changes together into one module.
- **Divergent Change**: one file or module is edited for several unrelated reasons. → split so each module changes for one reason.
- **Speculative Generality**: abstraction, parameters, or hooks added for needs the spec doesn't have. → delete it; inline back until a real need shows.
- **Message Chains**: long `a.b().c().d()` navigation the caller shouldn't depend on. → hide the walk behind one method on the first object.
- **Middle Man**: a class or function that mostly just delegates onward. → cut it, call the real target direct.
- **Refused Bequest**: a subclass or implementer that ignores or overrides most of what it inherits. → drop the inheritance, use composition.

### 4. Start the reviewers in parallel

Start every reviewer at the same time, and aggregate the reports they return. Each reviewer gets the same brief, which should include:

- The absolute path of the checkout to review.
- The rule: "This is a read-only review. Do not edit, create, delete, stage, commit or push anything, and do not switch branches. Only read files and run read-only commands."
- The diff command and the commit list.
- The path or fetched contents of the spec, or "no spec available".
- The list of standards-source files you found in step 3, **plus the smell baseline from step 3** pasted in full (the reviewer has no other access to it).
- The **Standards** brief: "Report, per file/hunk where relevant, (a) every place the diff violates a documented standard: cite the standard (file + the rule); and (b) any baseline smell you spot: name it and quote the hunk. Distinguish hard violations from judgement calls: documented-standard breaches can be hard, but baseline smells are always judgement calls, and a documented repo standard overrides the baseline. Skip anything tooling enforces."
- The **Spec** brief: "Report: (a) requirements the spec asked for that are missing or partial; (b) behaviour in the diff that wasn't asked for (scope creep); (c) requirements that look implemented but where the implementation looks wrong. Quote the spec line for each finding."
- The **Bugs** brief: "Report wrong behaviour, regressions, edge cases that break, risks to data, security problems, and unintended side effects. For each, give the file and line, what goes wrong, and a concrete scenario that triggers it."
- The output format: "Label every finding with its type (Bug, Spec, Standards or Suggestion), the file and line, and its severity: `blocking` or `minor`."

If any reviewer fails, times out or returns no usable report, the entire review fails: cancel the reviewers still running (`task_cancel`), don't aggregate partial results, and tell the user which reviewer failed and what happened.

### 5. Aggregate

Merge the reviewers' findings into one list, and dedupe findings that describe the same problem. The final review summary should include:

- Bugs in the code or in the way things are implemented. These are blocking unless every reviewer who reported it marked it `minor`.
- Deviations from the specs. These are blocking unless every reviewer who reported it marked it `minor`.
- Violations of documented standards. These are blocking if any reviewer who reported it marked it `blocking`.
- Any non-blocking suggestions or improvements found while reviewing the code. Baseline smells go here.

Display those findings in a clear and structured manner: minimize verbosity while ensuring all important details are captured. Use one table with these columns: type of issue, description (with file and line), whether it is blocking, and found by. In "found by", list every reviewer that reported the finding, joined with `+` (e.g. `Opus`, `Opus + Sol`, `Opus + Fable`), or `All` when every reviewer in the run reported it. Put the blocking findings first. If the reviewers disagree, for example on whether a finding is real or blocking, say so in the description.

End with a one-line summary: the number of blocking and non-blocking findings.
