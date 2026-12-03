#!/bin/bash
# Claude Code status line: model, folder + branch, context, usage limits.

input=$(cat)

IFS=$'\t' read -r model effort dir ctx five five_reset week week_reset < <(
  jq -r '[
    .model.display_name,
    (.effort.level // ""),
    .workspace.current_dir,
    (.context_window.used_percentage // ""),
    (.rate_limits.five_hour.used_percentage // ""),
    (.rate_limits.five_hour.resets_at // ""),
    (.rate_limits.seven_day.used_percentage // ""),
    (.rate_limits.seven_day.resets_at // "")
  ] | @tsv' <<<"$input"
)

dim=$'\033[2m'
reset=$'\033[0m'
sep=" ${dim}│${reset} "

# Green under 50 %, yellow under 80 %, red from 80 %.
color() {
  if (( $1 >= 80 )); then
    printf '\033[31m'
  elif (( $1 >= 50 )); then
    printf '\033[33m'
  else
    printf '\033[32m'
  fi
}

out=$'\033[36m'"$model${reset}"
[ -n "$effort" ] && out+=" ${dim}$effort${reset}"

folder=$(basename "$dir")
branch=$(git -C "$dir" branch --show-current 2>/dev/null)

if [ -n "$branch" ]; then
  dirty=""
  [ -n "$(git -C "$dir" status --porcelain -uno 2>/dev/null | head -1)" ] && dirty="*"
  folder+=" ${dim}($branch$dirty)${reset}"
fi

out+="$sep$folder"

[ -n "$ctx" ] && out+="${sep}ctx $(color "$ctx")$ctx%${reset}"

if [ -n "$five" ]; then
  out+="${sep}5h $(color "$five")$five%${reset} ${dim}↻$(date -d "@$five_reset" +%H:%M)${reset}"
fi

if [ -n "$week" ]; then
  out+="${sep}7d $(color "$week")$week%${reset} ${dim}↻$(date -d "@$week_reset" '+%a %H:%M')${reset}"
fi

printf '%s' "$out"
