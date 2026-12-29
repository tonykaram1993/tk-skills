---
name: tk-demo
description: "Capture screenshots and video of a UI change: before/after, every affected state, compared with the design, ready for the user or the PR. Use for 'show me screenshots', 'before and after', 'make a video for the PR/MR'."
disable-model-invocation: true
---

Repo rules win. Never write to shared or deployed data while capturing.

1. **List** every screen and state the change touches: empty, loading, error, filled, hover/focus, disabled, light/dark, mobile/desktop where relevant.
2. **Before:** capture from the base branch in a separate worktree, so the user's tree is untouched.
3. **After:** the same states, viewport and data, from the final code. Capture only after the last code change; recapture if the code changes again.
4. **Design:** when one exists, put it beside the capture and list differences (size, colour, spacing, text; for an approved `tk-prototype` prototype, only layout, behaviour and details the user chose). Fix those the spec doesn't overrule, then recapture. When called from `tk-done`, only list them: a fix goes back through its checks and review.
5. **Video:** short clips, one flow each, covering every touched interaction. Keep each file under 20 MB: record only the relevant area (the app viewport or the changed component, not the whole screen), at a lower resolution and frame rate, and compress (e.g. `ffmpeg -vf scale=1280:-2 -r 15 -c:v libx264 -crf 28`). Check the size and re-encode or split if it's over.
6. Save to the scratch directory, not the repo, as `<state>-before` / `<state>-after`. Show them inline and give the paths. For a PR/MR, never upload media to an outside host; list the paths for the user to drag into the description.
7. Stop the server you started for the before worktree, then remove that worktree. Links to dependency folders don't count as files to keep (`tk-git-cleanup`, **Clean up after a thread**, step 1): use `--force` only as step 3.1 there allows.
