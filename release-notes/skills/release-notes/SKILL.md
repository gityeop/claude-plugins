---
name: release-notes
description: Write release notes, changelogs and "What's New" text that users actually read — benefit-first, grouped by what users do, scannable in 30 seconds. Use when the user asks to write or rewrite release notes, a changelog entry, a GitHub release body, App Store / Sparkle "What's New" text, an update announcement (email, Slack, X), or says "릴리즈 노트", "업데이트 내역", "변경사항 정리", "what's new", "changelog". Works from git history, merged PRs, tags, issue lists, or a pasted list of changes.
---

# Release notes people actually read

Release notes are not documentation and not a commit log. They are a short update a user scans in about 30 seconds to answer three questions:

1. **What can I do now that I couldn't before?**
2. **Does this affect me?**
3. **Do I have to do anything?**

Every rule below serves those three questions.

## Core rules

1. **Lead with the user benefit, not the implementation.** Every line answers "why should I care?" first. The change itself comes second, if at all.
   - ✗ `Refactored clipboard listener to use NSPasteboard changeCount polling`
   - ✓ `Copied text now shows up instantly, even right after waking from sleep`
2. **Group by what users do, not by how the code is organized.** Use task or outcome headings ("Writing faster", "Sharing", "Fixed: things that got in your way"), never component names, ticket types or `feat:/fix:/chore:` buckets.
3. **Put the key info first.** Open with a 1–3 sentence summary: the single most important change, who it affects, and whether action is needed. A reader who stops there should still know what matters.
4. **Action required goes at the very top, unmissable.** Breaking changes, migrations, removed features, new permissions, price or plan changes: say what changes, who is affected, exactly what to do, and by when.
5. **Write for scanning.** Short bullets (one idea each, ideally one line), bold the key phrase, no paragraphs over 3 lines, most important item first in every group.
6. **Use the user's words.** Name things the way they appear in the UI. No internal codenames, ticket IDs, class names, or jargon in user-facing notes.
7. **Be concrete.** Numbers and specifics beat adjectives: "Search opens in under 0.2s (was ~1s)" beats "Improved performance". If you can't say what got better, ask or cut it.
8. **Cut what users can't notice.** Refactors, dependency bumps, CI, internal tooling, test changes: omit from user notes (they may go in a developer section — see Audiences).
9. **Bug fixes describe the symptom the user saw**, not the cause: "Fixed: the app no longer freezes when pasting large images" — not "Fixed race condition in ImageDecoder".
10. **Link out instead of cramming.** Complex changes get one line plus a link to docs, a guide, or a short video/GIF.
11. **Be honest and human.** Admit known issues and regressions plainly. Thank reporters/contributors when relevant. No hype words ("revolutionary", "blazing", "exciting") and no filler ("various improvements and bug fixes" as the whole note).

## Workflow

### 1. Gather the raw changes
Use whatever is available, in this order of preference:
- A list the user pasted, or a range they named.
- Git: find the previous release (`git describe --tags --abbrev=0`, or `git tag --sort=-creatordate | head`), then `git log <prev>..HEAD --no-merges --pretty='%h %s'`. Read the diff (`git diff --stat`, then specific files) for any commit whose user impact is unclear from its message.
- Merged PRs since the last release (`gh pr list --state merged --search "merged:>=YYYY-MM-DD"` or the REST API when GraphQL is unavailable), their titles, bodies and linked issues.
- An existing `CHANGELOG.md`, `appcast.xml`, or previous release notes — **match their established format, heading style and language** unless the user asks to change it.

If none is available, ask the user for the list of changes. Do not invent changes.

### 2. Triage each change
For every change, decide:
| Question | Outcome |
|---|---|
| Will a user notice it? | No → drop (or developer section) |
| Does it require user action / break something? | Yes → "Action required" block at top |
| Is it the biggest win of the release? | Yes → headline |
| Otherwise | New / Improved / Fixed, grouped by user task |

Merge related commits into one user-facing line. Five commits fixing one feature = one bullet.

### 3. Rewrite each line benefit-first
Template: **[what the user can now do / what's better]** — [how / where, briefly]. Optional: (thanks @reporter) or [Learn more](link).

Check each line: Would a non-engineer user understand it? Does it say why it matters? Could it be shorter?

### 4. Assemble using the template for the target channel
See "Templates" below. Pick the channel the user named; if unclear, default to a Markdown changelog / GitHub release.

### 5. Self-review before handing over
- [ ] Summary at top answers: what's new, who's affected, any action needed
- [ ] Action-required items are first and say exactly what to do
- [ ] Every bullet leads with a benefit; no implementation-first lines
- [ ] Grouped by user task/outcome, not by code area or commit type
- [ ] No ticket IDs, class names, codenames or unexplained jargon (user-facing version)
- [ ] Scannable in ~30 seconds; nothing longer than it needs to be
- [ ] Every claim is backed by an actual change in the source material
- [ ] Version number and date are correct
- [ ] Language matches the product/previous notes (Korean product → Korean notes)

Then show the draft, and list separately any changes you dropped or were unsure about so the user can confirm.

## Audiences

Write the user-facing version first. Produce extra versions only when asked or clearly needed:
- **End users** (default): benefits, plain words, task grouping.
- **Developers / API consumers**: add a "For developers" section or separate notes with API changes, deprecations, migration code, version requirements. Technical precision is good here — but still lead with impact.
- **Internal / team**: can include ticket links and implementation notes.
- **Store listings** (App Store, Play Store, Mac App Store): plain text, no Markdown, top 1–3 changes, respect length limits (App Store "What's New" max 4000 chars; the first ~2 lines show before "more").

## Templates

### Markdown changelog / GitHub release
```markdown
## v1.4.0 — 2026-12-07

**Summary:** One or two sentences: the biggest change and who it's for. Say "No action needed" or point to the action below.

> ⚠️ **Action required:** What changed, who is affected, exactly what to do (and by when).

### ✨ New
- **Benefit-led headline** — short how/where. [Learn more](link)

### 🚀 Improved
- **What's better for the user** — concrete detail (number if possible).

### 🐛 Fixed
- **Symptom the user saw** no longer happens — context if useful. (thanks @reporter)

### Known issues
- What, who's affected, workaround.
```
Drop empty sections. Rename section headings to user tasks when a release has several items in one area (e.g. "Writing", "Sharing").

### In-app / Sparkle "What's New" (short)
```
v1.4.0
• Headline benefit in one line
• Second most important change
• Fixes for <symptom users noticed>
```
3–5 bullets max, no links unless the surface supports them.

### Announcement (email / Slack / X)
One-line hook with the headline benefit → 2–3 bullets → one call to action (update / try it / read more). For X, a single post with the headline and a link.

## Korean output (한국어 작성 시)

- 사용자 관점의 쉬운 말로 쓴다. "~를 리팩터링했습니다" 대신 "~가 더 빨라졌어요".
- 한 제품 안에서 문체를 통일한다 (기존 노트가 해요체면 해요체, 합니다체면 합니다체).
- 섹션 예시: `새로워진 점` / `개선된 점` / `고친 문제` / `꼭 확인해 주세요` (조치 필요).
- 버그 수정은 증상으로: "긴 이미지를 붙여 넣을 때 앱이 멈추던 문제를 고쳤어요".

See `references/examples.md` for before/after rewrites.
