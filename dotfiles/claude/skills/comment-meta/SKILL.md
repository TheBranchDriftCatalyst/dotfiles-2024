---
name: comment-meta
description: Use whenever writing or editing a Jira comment, a GitHub PR comment, a PR review, or a review-thread reply that leaves anything outstanding — an action item, a follow-up, a release step, a doc change, a decision someone still has to make — and whenever marking such an item done or declined. Covers the hidden todo marker (<text> <!-- todo(...) -->) that makes those items machine-trackable in the operator report. Trigger even if the user never says "todo".
---

# Comment meta-syntax: the todo marker

Outstanding items in Jira/PR comments are tracked by catalyst (per-ticket
`dev-todos.md`, the cross-ticket rollup, the board's todos page). They are only
tracked if written with a todo marker. **You decide the values; code owns the
syntax**: catalyst reads each marker exactly as posted. A PreToolUse hook
(`catalyst hook pretooluse`) checks every marker against the grammar below
before the comment posts: if one is wrong the post is blocked and the error
says exactly what to fix — fix it and resend. When it passes, the hook tells
you the id each new todo is tracked under.

## The grammar (live — this is the actual file the hook validates against)

!`cat "${CLAUDE_SKILL_DIR}/grammar.yaml"`

## Writing a todo

The same form on GitHub and Jira: write the text, then a hidden HTML-comment
marker at the **end** of the same line.

```
Flip the payments flag in prod after the deploy <!-- todo(type=release-checklist owner=human) -->
Confirm the new SLA with the vendor <!-- todo(type=other label="Vendor contract" owner=human) -->
Flipped at 14:02, see deploy #812 <!-- todo(id=flip-the-payments-flag-in-prod status=done) -->
```

- **Never write `@todo(...)`.** On GitHub it is an @-mention that pings the user
  `todo`; the hook rejects it on both sites.
- **GitHub:** post with `gh` as usual (`gh pr comment`, `gh pr review`,
  `gh api …/replies`) or `catalyst pr comment`. The marker is hidden by GitHub.
- **Jira:** post with `catalyst ticket comment <KEY> -F <file>` (add
  `--reply-to <comment-id>` for a reply). Jira shows HTML comments as literal
  text, so catalyst cuts the marker out of the visible comment and stores only
  its fields (id, type, owner, status, label) in a hidden comment property.
  **One todo per Jira comment**: the comment's visible text becomes the todo's
  text, so keep the comment to that item. The Atlassian MCP cannot store the
  property, so the hook blocks a todo sent through it and points you here.
- The tag is the only metadata in a comment. Don't add links, comment ids or
  other provenance to it or around it: catalyst works out where a todo was
  raised from comment metadata and keeps that locally.
- One todo per line (not inside a table or code block); the line may be a
  bullet. The visible text is what a human reads, so make it say what is
  outstanding, who has to act, and why it isn't closed yet.
- `key=value` pairs, space-separated; quote a value containing spaces
  (`label="..."`).
- **New todo:** `type=` is required; `owner=`/`status=` default per the grammar.
  Omit `id=` — one is generated from the text and shown back to you. Editing
  the text later changes a generated id, so close it with the id you were shown.
- **Update an existing todo:** pass its `id=` verbatim (from the earlier
  comment or the ticket's `dev-todos.md`) with what changes: `status=done`,
  `status=declined`, `owner=…`. What you omit stays unchanged; `id=` alone is a
  note. Never invent a new id for an existing item — that creates a duplicate.
- `type=other` needs `label="..."`; if you keep reaching for the same label,
  suggest adding it as a real type in `grammar.yaml`.

## Closing or noting a todo: prefer the command

To close a todo or add a note, use catalyst rather than hand-writing the reply.
It posts to the comment that raised the todo (a native review-thread reply, or
a new comment on a PR conversation or Jira) with just your note and the tag,
and updates `dev-todos.md` at once:

```
catalyst todo close <KEY> <id> --status done --note "Flipped at 14:02, deploy #812" --dry-run
catalyst todo close <KEY> <id> --status declined --note "Flag removed instead"
catalyst todo note  <KEY> <id> --note "Waiting on the ops window"
```

Run with `--dry-run` first to see the exact body and where it goes.

## Choosing values

- **type** — the category from `types` that best fits; read the descriptions.
- **owner** — `human` when a person must decide/act/approve; `assistant` only
  when you will genuinely do it yourself.
- **status** — the state as of *this* comment, not a history. `done` says where
  it was done; `declined` gives the reasoning (a declined item with no reason
  reads like one nobody looked at).

## Don't

- Don't write `@todo(...)` anywhere. Older `@todo` comments are still read.
- Don't write the older canonical forms (`<!-- pr-todo … -->`, `[todo …]`).
  They are still read in old comments, but they need a hand-written id and a
  fixed field order.
- Don't post a todo to Jira through the Atlassian MCP; use `catalyst ticket
  comment`.
- Don't use todo markers for in-code TODOs — source files follow the repo's own
  convention (see `pr-review-conventions` §4).
- Don't post a TODO-ish sentence without the marker when it should be tracked;
  untracked prose never reaches the operator report.
