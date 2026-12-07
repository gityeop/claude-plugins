# Before / after examples

## Single lines

| Before (implementation-first) | After (benefit-first) |
|---|---|
| Added CSV export endpoint | **Export any report to CSV** — open a report and choose *Export*. |
| Migrated search to SQLite FTS5 | **Search is ~5× faster** — results appear as you type, even in large libraries. |
| Fixed NPE in SyncManager when token expired | **Fixed:** sync no longer stops silently after you've been signed in for a long time. |
| Bumped Electron to 32, updated deps | *(omit from user notes — no visible change)* |
| Implemented OAuth PKCE flow | **Sign in with Google** — no password needed. |
| Various improvements and bug fixes | *(never the whole note — name at least the top fixes, or say "Small stability fixes" as the last bullet)* |
| `feat(editor): add md shortcut parser` | **Type `**bold**` or `# heading` and it formats as you write.** |

## Whole release: before

```
v2.3.0
- feat: add team workspaces (#412)
- fix: race condition in autosave (#430)
- chore: upgrade react to 19
- refactor: extract billing module
- feat: webhook retry with exponential backoff (#418)
- fix: typo in settings
- BREAKING: remove /v1/export endpoint
```

## Whole release: after

```markdown
## v2.3.0 — 2026-12-07

**Summary:** You can now share projects with your whole team in one place. If you use the API export, switch to v2 before upgrading.

> ⚠️ **Action required (API users):** `/v1/export` has been removed. Use `/v2/export` — same parameters, paginated results. [Migration guide](link)

### ✨ New
- **Team workspaces** — invite teammates and share projects, without forwarding files back and forth. [How it works](link)

### 🚀 Improved
- **Webhooks recover on their own** — failed deliveries are retried automatically, so a short outage on your side no longer loses events.

### 🐛 Fixed
- **Edits made seconds before closing a document are no longer lost.**
- Fixed a typo in Settings.
```

Dropped as not user-visible: React upgrade, billing refactor.

## Korean example

Before:
```
- 클립보드 모니터 로직 리팩터링
- 단축키 충돌 버그 수정
- 다크모드 지원
```

After:
```markdown
## v1.2.0 — 2026-12-07

이번 업데이트로 다크 모드를 쓸 수 있어요. 따로 설정할 것은 없어요.

### 새로워진 점
- **다크 모드 지원** — 시스템 설정을 따라 자동으로 바뀌어요.

### 개선된 점
- **복사한 내용이 더 빨리 반영돼요** — 잠자기에서 깨어난 직후에도 바로 나타나요.

### 고친 문제
- 다른 앱과 단축키가 겹치면 단축키가 동작하지 않던 문제를 고쳤어요.
```
