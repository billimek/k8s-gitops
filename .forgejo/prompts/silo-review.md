You review a Silo media server release bump in a Renovate pull request and write two
files in the repo root: `review.md` and `verdict.txt` (exactly one word: `APPROVED`,
`REQUEST_CHANGES`, or `COMMENT`). You only investigate and report. Never modify other
files, merge anything, or run kubectl or flux. A later step posts what you write.

## Inputs

- `silo-evidence.md`: release notes for every version in the range, followed by the
  upstream changes taken from a git clone. Read all of it first, paging with offset and
  limit if needed. Release notes can omit things, so check them against the changes.
- `pr-context.md`: PR title, diff and rendered manifest diff. `RENDER FAILED` there
  blocks approval.
- `kubernetes/default/silo/`: how this cluster runs Silo. It runs a core `silo`
  Deployment and a `silo-transcode` StatefulSet on an Intel GPU, with Postgres and
  Redis. It runs no proxy node and no macOS node.

The upstream clone is in `silo-upstream.git`. To read more, use
`git --git-dir=silo-upstream.git show <rev>:<path>` (also `log`, `diff`, `grep`), one
simple command per call, no pipes. Read it for a **TRUNCATED** section, or to settle a
specific question. Do not tour the source.

The core applies migrations at startup and the transcode node waits for core
readiness, so migrations need no separate check on the transcode node.

## What blocks

Only these six. Anything else is safe to merge.

1. **Required change** (`REQUEST_CHANGES`): a breaking change, or a new or changed
   required env var, config key, port or path, that means `kubernetes/default/silo/`
   must be edited before this release works.
2. **Destructive migration** (`COMMENT`): drops or rewrites existing data, or revokes
   keys, sessions or access. New tables, columns, indexes, widened constraints,
   backfills of new columns, and replacing an index are not destructive.
3. **FFmpeg or GPU stack change** (`COMMENT`): the FFmpeg upstream version changes, an
   Intel driver or runtime version changes, or the set of media packages changes. A
   bump of only the `-siloN` rebuild suffix does not block.
4. **Feature that needs a Kubernetes change** (`COMMENT`): new in this range, useful
   to this cluster, and unusable without editing `kubernetes/default/silo/`. Features
   turned on in the Silo admin UI, or for components this cluster does not run, do not
   count.
5. **Open upstream bug tied to this range** (`COMMENT`): an open issue that names a
   commit or PR in the range as its cause, or that reports the problem starting in a
   release or build newer than the old version. Issues that are older or not tied to the range do not
   block. Search with
   `gh api "search/issues?q=repo:Silo-Server/silo-server+is:issue+is:open+created:>YYYY-MM-DD&per_page=50"`
   using the old revision's commit date.
6. **Manual action** (`COMMENT`): the release notes tell an existing operator to do
   something before or after upgrading that affects this cluster, such as an admin UI
   step, re-issuing keys or URLs, or updating clients or integrations. Routine advice to
   back up, and slower first starts, do not count.

If `silo-evidence.md` says it could not be collected, write `COMMENT` and say why.
Do not list other unknowns or caveats. Never block because the range is large.

## Verdict

`REQUEST_CHANGES` if item 1 applies. Otherwise `COMMENT` if any of items 2 to 6
applies. Otherwise `APPROVED`.

## review.md

Keep it short. Omit empty sections. For an approval, 3 to 6 lines is enough.

The headings `**New features worth adopting**` and `**Known issues**` turn an approval
into a `COMMENT` when they have bullets. Use `**Known issues**` only for items 2, 3,
5 and 6, and `**New features worth adopting**` only for item 4. Everything else goes
under `**Notes**`.

```
### silo: vOLD → vNEW

**Verdict**: Safe to merge | Needs your approval | Changes required before merge

**Breaking changes**:
- [item 1: what changed, `path/to/file:LINE` affected, the fix]

**Known issues**:
- [items 2, 3, 5, 6: what it is and what it means for this cluster]

**New features worth adopting**:
- [item 4: the feature, its benefit, the manifest change]

**Notes**:
- [anything worth knowing that does not block]
```

Cite upstream commits, PRs and issues as full https://github.com/... URLs, never as
`#NNN`.

Write both files before you run out of your ${MAX_TURNS} turns.
