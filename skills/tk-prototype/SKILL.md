---
name: tk-prototype
description: "Show a UI idea as 5 clickable prototypes, some of what the user asked for and some suggested, each opening in the state the user would first see and saying what it really does, then change them on feedback until one is approved. Use for 'show me prototypes', 'I'm not sure how it should look', 'give me some designs to pick from'."
disable-model-invocation: true
---

Repo rules win. Prototypes only: never change the app's code here.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

1. **Read first:** the request, any spec or design, and the screens it touches. Take the app's real colours, fonts, spacing, icons and components, so a prototype looks like the app. With no app yet, pick a fitting style and say so. Ask first only if you can't tell what to prototype; otherwise state assumptions.
2. **Pick 5 ideas** (or the number the user gives), labelled A to E:
   - **Asked (A, B, C):** A is the user's idea as described; B and C are the same idea, each improved in a different way.
   - **Suggested (D, E):** other ways to solve the same problem.

   If the user gave a goal but no layout, A is the plainest reading of it; say so. If they described several ideas, each gets a prototype, plus at least one suggested, even if that makes more than 5. A number the user gives always wins: keep about the same split, and say which ideas you combined or left out. Each must differ in layout or interaction, not just colour or spacing.
3. **Build** one self-contained HTML page with all of them, each headed by its letter, name, *asked* or *suggested*, and one line on how it works, starting with how the user gets to it ("tap the bubble at the bottom right to open the chat"). Everything relevant to the decision is clickable.
   - **Start where the user starts:** each prototype opens in the state the user would first see in the real app, before any click: closed, collapsed or default, and empty only if the real app starts empty. If an opened or in-use state matters to the decision, show it as a second copy beside the first, already in that state and labelled with what got it there ("after tapping Chat"); both stay clickable.
   - **Show what it really does:** when the result of using it isn't visible on screen (copied as one picture or several, what's saved, sent or removed), say so in its line, and make the prototype show it where it can (a note of what was copied, a list of what was saved).

   Lay each out for the real screen size, scaled down or stacked if the viewer is narrower, with the same made-up, realistic data in each, including awkward cases (long text, a full list, an empty one). Keep the app's styles from mixing with the viewer's. Save it to the scratch directory, never the repo.
4. **Check before showing:** make sure each one opens in the user's first state, and its line says how to get in and what it does. Look at each one at its real size and at the width it will be shown (in T3, `html_preview` at 728px and 360px), in light and dark if the app has both, and try every control. If your tool can't click, run a script in a copy of the page that does and logs the results. Fix what's cut off, overlapping or dead; tell the user what you couldn't check.
5. **Show** the page inline (`html_render` in T3), or in the browser if you can't, and give its path so the user can open it full size. Never publish it unless asked. Below it: a table (prototype | what it does | good at | weak at), your recommendation in one line, any assumptions, and the question: pick one, mix some, or change something. "What it does" is what really happens when the user uses it, in plain words, including results the picture doesn't show, so two prototypes that look alike but behave differently can't be confused. Called by `tk-implement`, a prototype round's message never holds `tk-implement`'s numbered questions; when it started them without the user asking, the first round's message opens with `tk-implement`'s line on why, above the page and below any `tk-bug` handover.
6. **Iterate** for as many rounds as the user wants:
   - **Change** ("C, but bigger dots"): apply exactly that, keep the rest, call it C2, then C3.
   - **Mix** ("A with the bars from D"): a new prototype with the next free letter.
   - **One part** ("options for that button"): 5 versions of that part, built on the current favourite, with the next free letters.
   - **None fit:** ask what's off if the user didn't say, then show 5 new ideas with the next free letters.

   Build, check and show each round the same way (steps 3 to 5), but only what's new or changed, listing what changed. Never reuse a label. Save each round as a new file, so the user can go back to any version.
7. **Finish** when the user approves one (picking it without asking for changes counts): give its label and file path, the decisions it settles, and what it leaves open (states not shown, edge cases). If it departs from the spec, list where and ask which wins. It is now the design for layout, behaviour and any detail the user chose; all other sizes, spacing, colours and text come from the app's own components and real data. The prototype's code is throwaway: the later build follows the app's conventions. If that build won't happen in this thread, offer to save a copy outside the scratch directory, which can be cleared. Called by `tk-implement`: don't send this finish; go straight to its next message, a question round if anything is open (what the prototype leaves open and each departure from the spec are numbered questions there), else its updated summary; the rest, including any offer to save a copy, waits for its summary. Otherwise offer `tk-implement` to plan the build.

If the user stops without approving one, don't pick for them. Called by `tk-implement`: send nothing here; go straight to its next message, as for an approval (step 7), with the design as a numbered open question unless `tk-implement` counts it settled, and hold any offer to save the rounds for its summary. Otherwise say the design is still open and offer to save the rounds outside the scratch directory; if they want to go on planning in `tk-implement`, start or resume its rounds with the design as an open question.
