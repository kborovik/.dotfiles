#!/bin/sh
# Claude Code statusline: dir | branch | git counts | context usage
#
# Claude Code sends session data as JSON on stdin and shows what this prints.
# It runs the script often and cancels a slow run, so start few processes.
# Input fields: https://code.claude.com/docs/en/statusline.md

# One field per line, in the order of the `read` calls below.
fields=$(jq -r '
  .cwd // "",
  (.context_window.used_percentage | if . == null then "" else round end)
')

{
  IFS= read -r cwd
  IFS= read -r ctx
} <<EOF
$fields
EOF

[ -n "$cwd" ] || cwd=$PWD
dir=${cwd##*/}
[ -n "$dir" ] || dir=$cwd

# Real ESC byte. It lets `printf '%s'` print the line, which, unlike `%b`,
# never reinterprets backslashes in branch or directory names.
ESC=$(printf '\033')

# Catppuccin Macchiato, same roles as fish __fish_git_prompt_color_*
RED="${ESC}[38;2;237;135;150m"    # ed8796
YELLOW="${ESC}[38;2;238;212;159m" # eed49f
GREEN="${ESC}[38;2;166;218;149m"  # a6da95
TEAL="${ESC}[38;2;139;213;202m"   # 8bd5ca
BLUE="${ESC}[38;2;138;173;244m"   # 8aadf4
MAUVE="${ESC}[38;2;198;160;246m"  # c6a0f6
GRAY="${ESC}[38;2;128;135;162m"   # 8087a2
RESET="${ESC}[0m"

out="${YELLOW}${dir}${RESET}"

# No optional locks: a status refresh must not block a concurrent git commit.
if porcelain=$(git --no-optional-locks -C "$cwd" -c core.fsmonitor= \
  status --porcelain=v2 --branch --ahead-behind 2>/dev/null); then
  oid='' branch=''
  ahead=0 behind=0 staged=0 changed=0 untracked=0

  # Header lines:  "# branch.head main", "# branch.ab +1 -2"
  # Change lines:  "1 XY ...", X is the index, Y is the worktree, "." is none
  while read -r kind key val extra; do
    case $kind in
      '#')
        case $key in
          branch.oid) oid=$val ;;
          branch.head) branch=$val ;;
          branch.ab) ahead=${val#+} behind=${extra#-} ;;
        esac
        ;;
      1 | 2 | u)
        case $key in .*) ;; *) staged=$((staged + 1)) ;; esac
        case $key in *.) ;; *) changed=$((changed + 1)) ;; esac
        ;;
      '?') untracked=$((untracked + 1)) ;;
    esac
  done <<EOF
$porcelain
EOF

  [ "$branch" = "(detached)" ] && branch=$(printf '%.7s' "$oid")
  # No PR number here: the built-in Claude Code footer already shows it.
  out="${out}  ${TEAL}${branch}${RESET}"

  [ "$ahead" -gt 0 ] && out="${out}  ${BLUE}↑${ahead}${RESET}"
  [ "$behind" -gt 0 ] && out="${out}  ${BLUE}↓${behind}${RESET}"
  [ "$staged" -gt 0 ] && out="${out}  ${GREEN}+${staged}${RESET}"
  [ "$changed" -gt 0 ] && out="${out}  ${RED}!${changed}${RESET}"
  [ "$untracked" -gt 0 ] && out="${out}  ${MAUVE}^${untracked}${RESET}"
  [ "$staged$changed$untracked" = 000 ] && out="${out}  ${GREEN}✓${RESET}"
fi

# Share of the auto-compact window in use. Empty before the first response.
[ -n "$ctx" ] && out="${out}  ${GRAY}ctx ${ctx}%${RESET}"

# The trailing newline lets the fullscreen renderer measure the row.
printf '%s\n' "$out"
