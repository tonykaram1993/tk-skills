---
name: tk-demo
description: "Capture screenshots and video of a UI change: before/after, every affected state, compared with the design, ready for the user or the PR. Use for 'show me screenshots', 'before and after', 'make a video for the PR/MR'."
---

1. **List** every screen and state the change touches: empty, loading, error, filled, hover/focus, disabled, light/dark, mobile/desktop where relevant.
2. **Before:** capture from the base branch in a separate worktree, so the user's tree is untouched.
3. **After:** the same states, viewport and data, from the final code. Capture only after the last code change; recapture if the code changes again.
4. **Design:** when one exists, put it beside the capture and list differences (size, colour, spacing, text). Fix those the spec doesn't overrule, then recapture.
5. **Video:** short clips, one flow each, covering every touched interaction.
6. Save to the scratch directory, not the repo, as `<state>-before` / `<state>-after`. Show them inline and give the paths.
