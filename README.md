# magit.kak

A Magit-inspired porcelain for [Kakoune](https://kakoune.org/). Ships the daily
and weekly git verbs as first-class transients, a status buffer, a log browser,
blame overlay, interactive rebase, stash/worktree/submodule/bisect sections,
and more — keyboard-first, kakoune-native.

Covers ~99% of [Magit](https://magit.vc/)'s daily commands and ~97% of its
weekly commands. 19 self-contained modules; no external dependencies beyond
`git`, `awk`, `sed`, `perl` (for blame), and a POSIX shell.

## Install

### via [kak-bundle](https://codeberg.org/jdugan6240/kak-bundle)

```kak
bundle magit.kak https://github.com/saifulapm/magit.kak %{
    # Opt-in: the suggested `<space>g` bindings.
    source "%opt{bundle_path}/magit.kak/plugin-bindings.kak"
}
```

kak-bundle auto-sources every `.kak` file under `rc/` on load. The bindings
file is intentionally NOT under `rc/` so that you can opt out or provide your
own keymap.

## Quick start

After install:

1. Open kakoune inside a git worktree.
2. Press `<space>g g` → `*magit-status*` opens.
3. Press `<space>g` (and hold) to see every binding in autoinfo.

## Keybinding cheatsheet (from `plugin-bindings.kak`)

All under the `<space>g` user-mode.

| Key | Action |
|---|---|
| `g` | magit status |
| `l` / `L` | log / reflog |
| `b` | branches buffer |
| `d` / `D` / `'` | diff (menu / staged / context-aware) |
| `c` | commit transient |
| `P` / `F` / `f` | push / fetch / pull |
| `M` / `A` / `V` / `r` | merge / cherry-pick / revert / rebase |
| `t` / `X` / `e` / `z` | tag / reset / remote / stash |
| `w` / `o` / `i` | worktree / submodule / bisect |
| `C` / `I` / `N` | clone / gitignore / patch |
| `x` | conflict resolve |
| `.` | file dispatch (current buffer) |
| `m` | toggle blame |
| `s` / `u` | stage / unstage selection |
| `n` / `p` | next / previous hunk |
| `W` | toggle WIP auto-snapshot |
| `<ret>` | commit for current line |

Inside `*magit-status*`: `s`/`u` stage/unstage at cursor, `<a-k>`/`K` discard,
`<tab>` fold, `t` section-jump menu, `V` reverse to worktree.

Inside `*magit-log*`: `<ret>` view commit, `O` log another ref, `T` filter,
`~` toggle margin, `V` revert at cursor.

Inside blame overlay: `s` cycle display style, `B` recursive blame, `<ret>`
jump to commit.

**Press `?` inside any magit buffer** to see an autoinfo listing of every
buffer-local binding with its docstring — no need to memorize.

Full details: see each module's header comment under `rc/`.

## Startup cost

magit.kak adds effectively nothing to Kakoune startup. The transient engine
(`magit-transients`, the one heavy module) is lazy-loaded — it is required on
the first push / pull / fetch / merge / cherry-pick / revert / rebase / tag /
reset / remote / stash transient (or first diff/log/commit transient), then
stays loaded for the rest of the session. The first such command therefore
pays a one-time ~250 ms load; everything else, including `*magit-status*`, is
available immediately at launch.

## Recommended kakoune settings

Enable `autoreload` so file buffers refresh automatically when magit operations
(rebase / stash apply / revert / reset) mutate the worktree:

```kak
set-option global autoreload true
```

Without this, kakoune warns "file changed on disk" on the next keystroke in
any affected buffer; you then must `:edit!` to reload.

## What's shipped

33/51 Magit 4.5.0 transients implemented, plus:

- Status buffer with full sectioning + folding + section-jump menu.
- Commit transient with extend / amend / reword / fixup / squash /
  instant-fixup / instant-squash.
- Interactive rebase with reword batching (single-buffer edit of N messages)
  and edit-verb pause/continue.
- Blame overlay with recursive walk, blob blame from show buffer, style cycle.
- Merge preview / nocommit / editmsg variants.
- Log with graph, SHA linemap, filters, other-ref prompt, author+age margin.
- Stash section + create transient with `--include-untracked` / `--all` /
  `--keep-index` / `--staged` / branch-from-stash.
- Worktree + submodule + bisect transients, each with a status-buffer section.
- WIP auto-snapshots to `refs/wip/wtree/<branch>` on every save.
- 2-way and diff3 conflict-marker helpers.
- Patch transient (format-patch / apply / am with --continue/--abort).
- Clone transient (regular / shallow / bare / mirror / sparse).
- Gitignore transient (top / subdir / .git/info/exclude) with pre-fill.

## What's NOT shipped (intentional)

- `magit-dispatch` popup — kakoune's built-in user-mode autoinfo covers it.
- Ediff — replaced by `<space>g x` conflict helpers.
- Dired / bookmark / autorevert — Emacs-specific.
- Subtree / bundle / notes / sparse-checkout standalone / list-repositories /
  absorb / request-pull — niche; open an issue if you need one.

## Credits

- [Magit](https://magit.vc/) by Jonas Bernoulli and contributors — the
  reference design.
- Kakoune community for `provide-module`, `flag-lines`, transient-as-user-mode,
  and `%sh{}` patterns that make this possible in ~4k lines of kakscript.

## License

MIT. See [LICENSE](LICENSE).
