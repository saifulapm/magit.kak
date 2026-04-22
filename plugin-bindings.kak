# magit.kak — suggested keybindings under the `<space>g` user-mode.
#
# This file is NOT loaded automatically. To use these bindings, either:
#
#   1. Source this file from your kakrc, e.g.:
#        source "%opt{bundle_path}/magit.kak/plugin-bindings.kak"
#
#      With kak-bundle the full invocation looks like:
#        bundle magit.kak https://github.com/saifulapm/magit.kak %{
#            source "%opt{bundle_path}/magit.kak/plugin-bindings.kak"
#        }
#
#   2. Copy the block below into your own kakrc and customize the keys.
#
# Entry: press `<space>g` to enter the `git` user-mode; kakoune's
# built-in autoinfo will show every binding and its docstring. Any
# binding can be replaced by re-mapping `map global git <key> ...` after
# this file is sourced.

declare-user-mode git
map global user g ':enter-user-mode git<ret>' -docstring 'magit'

# --- Top-level entry points ---------------------------------------------
map global git g     ':magit-status<ret>'                  -docstring 'magit status'
map global git l     ':magit-log<ret>'                     -docstring 'log'
map global git L     ':magit-reflog<ret>'                  -docstring 'HEAD reflog'
map global git b     ':magit-branch-dispatch<ret>'         -docstring 'branches buffer'

# --- Buffer-local operations (gutter, blame, hunk nav, stage-selection) -
map global git n     ':magit-next-hunk<ret>'               -docstring 'next hunk'
map global git p     ':magit-prev-hunk<ret>'               -docstring 'previous hunk'
map global git m     ':magit-blame-toggle<ret>'            -docstring 'toggle blame'
map global git s     ':magit-stage-selection<ret>'         -docstring 'stage selection'
map global git u     ':magit-unstage-selection<ret>'       -docstring 'unstage selection'
map global git <ret> ':magit-log-line<ret>'                -docstring 'commit for current line'

# --- Diff -----------------------------------------------------------------
map global git d     ':magit-diff-dispatch<ret>'           -docstring 'diff (menu)'
map global git D     ':magit-diff-staged<ret>'             -docstring 'diff staged preview'
map global git "'"   ':magit-diff-dwim<ret>'               -docstring 'diff (context-aware)'

# --- Commit + sequence verbs ---------------------------------------------
map global git c     ':magit-commit-dispatch<ret>'         -docstring 'commit transient'
map global git P     ':magit-push-dispatch<ret>'           -docstring 'push transient'
map global git F     ':magit-fetch-dispatch<ret>'          -docstring 'fetch transient'
map global git f     ':magit-pull-dispatch<ret>'           -docstring 'pull transient'
map global git M     ':magit-merge-dispatch<ret>'          -docstring 'merge transient'
map global git A     ':magit-cherry-dispatch<ret>'         -docstring 'cherry-pick transient'
map global git V     ':magit-revert-dispatch<ret>'         -docstring 'revert transient'
map global git r     ':magit-rebase-dispatch<ret>'         -docstring 'rebase transient'

# --- Repo-scoped transients ----------------------------------------------
map global git t     ':magit-tag-dispatch<ret>'            -docstring 'tag transient'
map global git X     ':magit-reset-dispatch<ret>'          -docstring 'reset transient'
map global git e     ':magit-remote-dispatch<ret>'         -docstring 'remote transient'
map global git z     ':magit-stash-dispatch<ret>'          -docstring 'stash (create) transient'
map global git w     ':magit-worktree-dispatch<ret>'       -docstring 'worktree transient'
map global git o     ':magit-submodule-dispatch<ret>'      -docstring 'submodule transient'
map global git i     ':magit-bisect-dispatch<ret>'         -docstring 'bisect transient'
map global git C     ':magit-clone-dispatch<ret>'          -docstring 'clone transient'
map global git I     ':magit-gitignore-dispatch<ret>'      -docstring 'gitignore transient'
map global git N     ':magit-patch-dispatch<ret>'          -docstring 'patch transient (create/apply/am)'

# --- Working-tree helpers -------------------------------------------------
map global git x     ':enter-user-mode magit-conflict<ret>' -docstring 'conflict resolve'
map global git .     ':magit-file-dispatch<ret>'           -docstring 'file dispatch (this file)'
map global git W     ':magit-wip-toggle<ret>'              -docstring 'toggle WIP auto-snapshot'
