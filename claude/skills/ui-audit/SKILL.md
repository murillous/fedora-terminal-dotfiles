---
name: ui-audit
description: Audit a UI (page, component, screen or diff) against WCAG 2.2 AA and Nielsen's 10 usability heuristics, then fix the violations. Use when the user asks to audit, review or check accessibility, usability or UX of a screen, or says "ui-audit", "a11y", "WCAG", "heurísticas de Nielsen", or after building or changing any UI.
---

# ui-audit

Audit UI against WCAG 2.2 AA and Nielsen's 10 heuristics. Report violations with the criterion number. Fix them unless the user asked for a report only.

## 1. Define scope

The unit of audit is a page or flow, not a file. Never ask the user to list files one by one. Find the files yourself.

Pick the target in this order:
1. A URL or route the user named (`localhost:3000/`, `/pricing`). Audit the rendered page, then trace it to its source files: entry route or page file, the components it imports, global CSS and tokens.
2. A folder or "the whole project" / "landing page" / "site". Audit every page or route found there. For a single-page site (landing page), the page is the whole thing: audit all sections top to bottom.
3. Specific files the user named.
4. No argument: if a dev server is running or `package.json` has a dev script, audit the main page. Else audit changed UI files in the working tree (`git diff --name-only`, filter for `.tsx .jsx .vue .svelte .astro .html .css .scss`).
5. Ask one short question only if none of the above finds anything.

For large sites, list the pages found, audit them in order of traffic or importance (home, signup, checkout, pricing first), and report per page. Ask before auditing more than about 10 pages.

Read the target code and the project's design system, tokens and existing components before judging. Check for `AGENTS.md` or `CLAUDE.md` UI rules and apply them too.

## 2. Run automatic checks

Use what the project already has. Run only what exists:
- Lint: `eslint-plugin-jsx-a11y` or the Vue equivalent (check the ESLint config).
- Tests: `@axe-core/playwright`, `jest-axe`, `cypress-axe`.
- If a dev server runs or can start, drive the page with Playwright or the Chrome tools: take screenshots at 320px, 768px and desktop, run axe-core, and tab through the main flow.
- Lighthouse accessibility category, if installed.

If no tool exists, say so. Do not install anything without asking. Automatic tools find about one third of the problems, so the manual pass below is required.

## 3. Manual pass

### WCAG 2.2 AA

Perceivable
- 1.1.1 Informative images have `alt`. Decorative images use `alt=""`.
- 1.3.1 Structure uses semantic elements: headings in order, lists, landmarks, `<label>`, `<th scope>`.
- 1.3.5 Personal-data inputs have the correct `autocomplete`.
- 1.4.1 Color is never the only signal.
- 1.4.3 Text contrast is at least 4.5:1 (3:1 for large text). Compute it from real token values, in light and dark theme.
- 1.4.4 and 1.4.10 Page works at 200% zoom and 320px width with no horizontal scroll. Text uses relative units.
- 1.4.11 UI components and focus indicators have at least 3:1 contrast.
- 1.4.12 Layout survives increased text spacing. No fixed heights on text containers.

Operable
- 2.1.1 and 2.1.2 Everything works by keyboard. No focus trap except a modal that releases on Esc.
- 2.3.1 and `prefers-reduced-motion`: no flashing, motion can be reduced.
- 2.4.1 Skip link exists when navigation repeats.
- 2.4.2 Page has a unique `<title>`.
- 2.4.3 Focus order matches reading order.
- 2.4.7 and 2.4.11 Focus is visible and not hidden behind sticky headers. No bare `outline: none`.
- 2.5.7 Drag has a non-drag alternative.
- 2.5.8 Pointer targets are at least 24x24 px (prefer 44x44).

Understandable
- 3.1.1 `<html lang>` is set and correct.
- 3.2.3 and 3.2.4 Navigation and repeated components are consistent.
- 3.3.1 and 3.3.3 Errors name the field, describe the problem in text and suggest a fix.
- 3.3.2 Every input has a visible label. Placeholder is not a label.
- 3.3.7 No redundant re-entry of data in one flow.

Robust
- 4.1.2 Custom controls expose name, role and state. Prefer native elements. `<div onClick>` is a violation.
- 4.1.3 Status messages use `role="status"` or `aria-live`.
- Modals, menus, tabs and comboboxes follow WAI-ARIA Authoring Practices, including focus move, focus return and Esc.

### Nielsen heuristics

For each heuristic, find at least one concrete place in the UI that satisfies or violates it.
1. Visibility of system status: loading, progress and confirmation exist.
2. Match with the real world: wording fits the user's domain, no internal jargon.
3. User control and freedom: cancel, back and undo exist. Destructive actions are confirmed or reversible.
4. Consistency and standards: same thing, same look and same word everywhere.
5. Error prevention: early validation, safe defaults, impossible actions disabled with a reason.
6. Recognition over recall: options visible, labels stay next to fields, context kept.
7. Flexibility and efficiency: shortcuts, useful defaults, autofill.
8. Aesthetic and minimalist design: one primary action per screen, clear hierarchy, no noise.
9. Error recovery: plain-language messages that say what happened and how to fix it. No stack traces.
10. Help and documentation: contextual hints near the doubt.

Also check that these states exist: loading, empty, error, success, disabled, focus, hover.

## 4. Report

Use this format. Keep the report short. Sort by severity.

```
## UI audit: <target>

Checked: <tools run> + manual pass. Not checked: <what was skipped and why>.

### Blockers (WCAG A/AA fail, user cannot complete the task)
- [1.4.3] `Button.tsx:42` Text #999 on #fff is 2.85:1. Use #595959 (7:1).

### Major
- [N5] `SignupForm.tsx` Submit stays enabled with an empty email. Disable it or validate on blur.

### Minor
- ...

### Passed
<one line, only what was actually verified>
```

Rules for the report:
- Every finding has a criterion (WCAG number or Nielsen N1-N10), a location (`file:line` or selector) and a concrete fix.
- Report only what you verified. Never write "accessible" or "passes" for something you did not test. Say "not verified".
- Do not invent violations. If code was not read, say so.

## 5. Fix

Unless the user asked for a report only:
1. Fix blockers, then major issues. Make the smallest change that resolves each one.
2. Reuse existing components and tokens. Do not restyle beyond what the fix needs.
3. Re-run the automatic checks and show the result. If a violation remains, say so plainly.
4. List minor findings the user can decide on later. Do not fix them silently if the fix changes the visual design.

## Sources

- https://www.w3.org/TR/WCAG22/
- https://www.w3.org/WAI/WCAG22/quickref/
- https://www.w3.org/WAI/ARIA/apg/
- https://www.nngroup.com/articles/ten-usability-heuristics/
