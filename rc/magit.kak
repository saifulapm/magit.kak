# magit.kak — entry point. Sources the per-subsystem modules in dependency
# order. Shared state (options, faces, refresh, modeline-update, transient-
# toggle primitive) lives in this file; module-specific code (status, branch,
# commit, transients, show helpers) lives in `magit-<subsystem>.kak`.

declare-option -hidden str magit_version "0.1-phase1"

# --- State --------------------------------------------------------------
# Per-status-buffer line→(section, file, file_line) map. Populated at render.
# Format: str-list, one entry per buffer line: "section|file|file_line".
# section ∈ {head, untracked, unstaged, staged, recent, recent-commit,
#            stash, stash-entry, unpulled, unpulled-commit,
#            unpushed, unpushed-commit, rebase-progress, rebase-todo-line,
#            blank, unstaged-hunk, unstaged-line, unstaged-ctx,
#            staged-hunk,   staged-line,   staged-ctx}
declare-option -hidden str-list magit_status_linemap

# Per-transient accumulated args. One option per transient name.
declare-option -hidden str magit_commit_args ""

# Folded section kinds (space-separated). Entries: top-level section kind
# (head, untracked, unstaged, staged, stash, unpulled, unpushed, recent,
# rebase-progress). Consulted by magit-status-render.
declare-option -hidden str magit_status_collapsed ""

# Hooks/refresh bookkeeping
declare-option -hidden bool magit_in_refresh false

# --- Faces --------------------------------------------------------------
# Syntax: [fg][,bg][+attrs][@base]
set-face global MagitSection       '+b@header'
set-face global MagitFile          '+b'
set-face global MagitBranchLocal   green
set-face global MagitBranchRemote  cyan
set-face global MagitHunkHeader    cyan

# --- Refresh contract ---------------------------------------------------
# Called by every mutating magit-* command. Updates *magit-status* if open,
# and refreshes git_diff_flags in every open tracked-file buffer.
define-command -hidden magit-refresh-after-mutation %{
    try %{
        # If *magit-status* is open somewhere, re-render it.
        evaluate-commands -buffer '*magit-status*' magit-status-render
    }
    # Refresh the diff gutter in every open buffer. `-buffer *` is not a
    # wildcard; we iterate %val{buflist} via the quoted form and emit one
    # per-buffer command.
    evaluate-commands %sh{
        eval set -- "$kak_quoted_buflist"
        for buf; do
            printf "try %%{ evaluate-commands -buffer '%s' magit-gutter-update }\n" "$buf"
        done
    }
}

# --- Transient framework (flag-toggle) ---------------------------------
# Each transient is a pair: (user-mode <name> for keybindings, option <name>_args
# for accumulated flags). The dispatcher draws an info box summarizing the
# current flag state, then enters the user-mode with -lock. Keys in the
# user-mode either toggle a flag (re-drawing the info box) or fire an action.
#
# Toggle semantics: if FLAG is present in the args option, remove it; else
# append it (space-separated).

define-command magit-transient-toggle -params 2 -docstring 'toggle FLAG in OPT' %{
    # Two-phase toggle: phase 1 (this command) stashes the current option
    # value into register z so kakscript's %opt expansion gives us the
    # authoritative current value. Phase 2 (magit-transient-toggle-do) reads
    # the register in shell, computes, writes back via set-option.
    evaluate-commands -save-regs z %{
        # Build a dynamic kakscript line that expands %opt{$1} at emit time.
        evaluate-commands %sh{
            OB=$(printf '\173')
            CB=$(printf '\175')
            # set-register z %opt{OPTNAME} — OPTNAME comes from $1.
            printf 'set-register z %%opt%s%s%s\n' "$OB" "$1" "$CB"
        }
        magit-transient-toggle-do %arg{1} %arg{2}
    }
}

# Internal: reads the current option value from register z.
define-command -hidden magit-transient-toggle-do -params 2 %{
    evaluate-commands %sh{
        opt=$1
        flag=$2
        cur=$kak_reg_z
        case " $cur " in
            *" $flag "*)
                new=""
                for tok in $cur; do
                    [ "$tok" = "$flag" ] && continue
                    new="$new $tok"
                done
                new=${new# }
                ;;
            *)
                if [ -z "$cur" ]; then new=$flag; else new="$cur $flag"; fi
                ;;
        esac
        OB=$(printf '\173')
        CB=$(printf '\175')
        printf 'set-option global %s %%%s%s%s\n' "$opt" "$OB" "$new" "$CB"
    }
}

# magit-diff-dispatch: shipped in magit-diff module.
# magit-log: shipped in magit-log module.

# --- Sub-modules --------------------------------------------------------
# Each sub-module file contains `provide-module NAME %{ ... }`. We trigger
# execution via `require-module`. Two paths need to work:
#   1. Real kak + autoload: all magit-*.kak are autoloaded BEFORE magit.kak
#      (alphabetic sort puts `-` before `.`). But kak processes autoload
#      top-to-bottom and may run our top-level `require-module` calls before
#      a sibling's `provide-module` has been reached. Deferring to KakBegin
#      guarantees all of autoload has completed first.
#   2. Test harness (`kak -n`): no autoload. Harness sources each magit-*.kak
#      explicitly (which triggers `provide-module` registration), then
#      sources magit.kak. KakBegin has already fired, so the hook won't run
#      again — we also do a best-effort inline `require-module` below.
try %{ require-module magit-git }
try %{ require-module magit-show }
try %{ require-module magit-status }
try %{ require-module magit-branches }
try %{ require-module magit-commit }
try %{ require-module magit-transients }
try %{ require-module magit-rebase }
try %{ require-module magit-conflict }
try %{ require-module magit-log }
try %{ require-module magit-reflog }
try %{ require-module magit-diff }
try %{ require-module magit-file }
try %{ require-module magit-worktree }
try %{ require-module magit-submodule }
try %{ require-module magit-wip }
try %{ require-module magit-bisect }
try %{ require-module magit-clone }
try %{ require-module magit-gitignore }
try %{ require-module magit-patch }
hook -once global KakBegin .* %{
    try %{ require-module magit-git }
    try %{ require-module magit-show }
    try %{ require-module magit-status }
    try %{ require-module magit-branches }
    try %{ require-module magit-commit }
    try %{ require-module magit-transients }
    try %{ require-module magit-rebase }
    try %{ require-module magit-conflict }
    try %{ require-module magit-log }
    try %{ require-module magit-reflog }
    try %{ require-module magit-diff }
    try %{ require-module magit-file }
    try %{ require-module magit-worktree }
    try %{ require-module magit-submodule }
    try %{ require-module magit-wip }
    try %{ require-module magit-bisect }
    try %{ require-module magit-clone }
    try %{ require-module magit-gitignore }
    try %{ require-module magit-patch }
}
