#!/usr/bin/env bash
# Claude Code statusline: folder | model | ctx% | git | 5h left% | week left%
# Pipes style. Color-coded context: green<50, yellow 50-70, red>=70.
set -u

input=$(cat)
command -v jq >/dev/null 2>&1 || { printf '[statusline] jq required'; exit 0; }

model=$(printf '%s' "$input"      | jq -r '.model.display_name // .model.id // "?"')
model_id=$(printf '%s' "$input"   | jq -r '.model.id // ""')
cwd=$(printf '%s' "$input"        | jq -r '.workspace.current_dir // .cwd // ""')
transcript=$(printf '%s' "$input" | jq -r '.transcript_path // ""')

folder=$(basename "$cwd" 2>/dev/null)
[ -z "$folder" ] && folder="?"

ctx_max=200000
case "$model_id" in *1m*) ctx_max=1000000 ;; esac

ctx_used=0
if [ -n "$transcript" ] && [ -f "$transcript" ]; then
  reverse="tail -r"; command -v tac >/dev/null 2>&1 && reverse="tac"
  last_usage=$($reverse "$transcript" 2>/dev/null | grep -m1 '"usage"' || true)
  if [ -n "$last_usage" ]; then
    v=$(printf '%s' "$last_usage" | jq -r '
      (.message.usage // .usage // empty) as $u
      | ($u.input_tokens // 0)
      + ($u.cache_read_input_tokens // 0)
      + ($u.cache_creation_input_tokens // 0)
      + ($u.output_tokens // 0)
    ' 2>/dev/null)
    case "$v" in ''|null|0) ;; *) ctx_used=$v ;; esac
  fi
fi

if [ "$ctx_used" -gt 0 ] 2>/dev/null; then
  ctx_pct=$(( ctx_used * 100 / ctx_max ))
else
  ctx_pct=0
fi

esc=$'\033'
reset="${esc}[0m"; dim="${esc}[2m"; bold="${esc}[1m"
red="${esc}[31m"; green="${esc}[32m"; yellow="${esc}[33m"
blue="${esc}[34m"; magenta="${esc}[35m"; cyan="${esc}[36m"

if   [ "$ctx_pct" -ge 70 ]; then ctx_col="$red"
elif [ "$ctx_pct" -ge 50 ]; then ctx_col="$yellow"
else                             ctx_col="$green"
fi

git_seg=""
if [ -n "$cwd" ]; then
  branch=$(git -C "$cwd" rev-parse --abbrev-ref HEAD 2>/dev/null)
  if [ -n "$branch" ]; then
    dirty=$(git -C "$cwd" status --porcelain 2>/dev/null | awk 'END{print NR+0}')
    if [ -n "$dirty" ] && [ "$dirty" != "0" ]; then
      git_seg="${magenta}${branch}${reset}${dim}*${dirty}${reset}"
    else
      git_seg="${magenta}${branch}${reset}"
    fi
  fi
fi

# Remaining % of rate limits (from Claude Code's rate_limits field). Empty if absent.
limit_seg() { # $1 label, $2 jq path
  local used left col
  # window not started yet (e.g. right after reset) -> field missing -> treat as 0 used
  used=$(printf '%s' "$input" | jq -r "if .rate_limits then ($2 // 0) else empty end" 2>/dev/null)
  [ -z "$used" ] && return
  left=$(( 100 - ${used%.*} ))
  if   [ "$left" -le 10 ]; then col="$red"
  elif [ "$left" -le 30 ]; then col="$yellow"
  else                          col="$green"
  fi
  # 3 cubes, ceil: any remaining quota lights at least one
  local n=$(( (left * 3 + 99) / 100 )) bar="" i
  for i in 1 2 3; do
    if [ "$i" -le "$n" ]; then bar="${bar}${col}■"; else bar="${bar}${dim}□"; fi
  done
  printf '%s %s%s %s%s%%%s' "$1" "$bar" "$reset" "$col" "$left" "$reset"
}
sess_seg=$(limit_seg "5h" '.rate_limits.five_hour.used_percentage')
week_seg=$(limit_seg "week" '.rate_limits.seven_day.used_percentage')

sep=" ${dim}|${reset} "
out="${bold}${blue}${folder}${reset}${sep}${bold}${model}${reset}${sep}${ctx_col}ctx ${ctx_pct}%${reset}"
[ -n "$git_seg" ] && out="${out}${sep}${git_seg}"
[ -n "$sess_seg" ] && out="${out}${sep}${sess_seg}"
[ -n "$week_seg" ] && out="${out}${sep}${week_seg}"

printf '%s' "$out"
