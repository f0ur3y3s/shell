# oh-my-zsh foursight theme
# Adapted from clean and bureau themes
# Colors match the Carbonfox palette used by the oh-my-posh port (see posh/foursight.omp.json).

local user_symbol
local user_host="%B%F{#25be6a}%n@%m%f "
local current_dir="%B%F{#78a9ff}%~ %f"

ZSH_THEME_GIT_PROMPT_PREFIX="[ %F{#dfdfe0}"
ZSH_THEME_GIT_PROMPT_SUFFIX="%f ]"
ZSH_THEME_GIT_PROMPT_CLEAN="%F{#25be6a} ✓%f"
ZSH_THEME_GIT_PROMPT_AHEAD="%F{#33b1ff}▴%f"
ZSH_THEME_GIT_PROMPT_BEHIND="%F{#be95ff}▾%f"
ZSH_THEME_GIT_PROMPT_STAGED="%F{#25be6a}●%f"
ZSH_THEME_GIT_PROMPT_UNSTAGED="%F{#ee5396}●%f"
ZSH_THEME_GIT_PROMPT_UNTRACKED="%F{#ee5396}●%f"
ZSH_THEME_GIT_PROMPT_STASHED="(%F{#08bdba}*%f)"

# Functions to get current git status

git_info () {
  local ref
  ref=$(command git symbolic-ref HEAD 2> /dev/null) || \
    ref=$(command git rev-parse --short HEAD 2> /dev/null) || return
      echo "${ref#refs/heads/}"
    }

    git_status() {
      local result gitstatus
      gitstatus="$(command git status --porcelain -b 2>/dev/null)"

  # check status of files
  local gitfiles="$(tail -n +2 <<< "$gitstatus")"
  if [[ -n "$gitfiles" ]]; then
    if [[ "$gitfiles" =~ $'(^|\n)[AMRD]. ' ]]; then
      result+="$ZSH_THEME_GIT_PROMPT_STAGED"
    fi
    if [[ "$gitfiles" =~ $'(^|\n).[MTD] ' ]]; then
      result+="$ZSH_THEME_GIT_PROMPT_UNSTAGED"
    fi
    if [[ "$gitfiles" =~ $'(^|\n)\\?\\? ' ]]; then
      result+="$ZSH_THEME_GIT_PROMPT_UNTRACKED"
    fi
    if [[ "$gitfiles" =~ $'(^|\n)UU ' ]]; then
      result+="$ZSH_THEME_GIT_PROMPT_UNMERGED"
    fi
  else
    result+="$ZSH_THEME_GIT_PROMPT_CLEAN"
  fi

  # check status of local repository
  local gitbranch="$(head -n 1 <<< "$gitstatus")"
  if [[ "$gitbranch" =~ '^## .*ahead' ]]; then
    result+="$ZSH_THEME_GIT_PROMPT_AHEAD"
  fi
  if [[ "$gitbranch" =~ '^## .*behind' ]]; then
    result+="$ZSH_THEME_GIT_PROMPT_BEHIND"
  fi
  if [[ "$gitbranch" =~ '^## .*diverged' ]]; then
    result+="$ZSH_THEME_GIT_PROMPT_DIVERGED"
  fi

  # check if there are stashed changes
  if command git rev-parse --verify refs/stash &> /dev/null; then
    result+="$ZSH_THEME_GIT_PROMPT_STASHED"
  fi

  echo $result
}

get_git () {
  # ignore non git folders and hidden repos (adapted from lib/git.zsh)
  if ! command git rev-parse --git-dir &> /dev/null \
    || [[ "$(command git config --get oh-my-zsh.hide-info 2>/dev/null)" == 1 ]]; then
      return
  fi

  # check git information
  local gitinfo=$(git_info)
  if [[ -z "$gitinfo" ]]; then
    return
  fi

  # quote % in git information
  local output="${gitinfo:gs/%/%%}"

  # check git status
  local gitstatus=$(git_status)
  if [[ -n "$gitstatus" ]]; then
    output+=" $gitstatus"
  fi

  echo "${ZSH_THEME_GIT_PROMPT_PREFIX}${output}${ZSH_THEME_GIT_PROMPT_SUFFIX}"
}

# Function to get number of spaces for split first line
get_space () {
  local STR=$1$2
  local zero='%([BSUbfksu]|([FB]|){*})'
  local LENGTH=${#${(S%%)STR//$~zero/}}
  local SPACES=$(( COLUMNS - LENGTH - ${ZLE_RPROMPT_INDENT:-1} ))

  (( SPACES > 0 )) || return
  printf ' %.0s' {1..$SPACES}
}

# Function to generate a user symbol
generate_emoticon() {
  local eyes=("-" "^" "o" "O" "u" "•" "°" "⊙" "╹" "♥" "´" "ᵔ")
  local mouths=("v" "_" "o" "ᴗ" "‿" "ω" "w" "▽")

  local eye="${eyes[RANDOM % ${#eyes[@]} + 1]}"
  local mouth="${mouths[RANDOM % ${#mouths[@]} + 1]}"

  user_symbol="%F{#ee5396}(>${eye}${mouth}${eye})> %f%B%b"
}

_FOURSIGHT_LEFT="${user_host}${current_dir}"

# Function to hook precmd
foursight_precmd () {
  _FOURSIGHT_RIGHT="$(get_git)[ %* ]"
  _NUMSPACES=`get_space $_FOURSIGHT_LEFT $_FOURSIGHT_RIGHT`
  print -rP "$_FOURSIGHT_LEFT$_NUMSPACES$_FOURSIGHT_RIGHT"
}

setopt prompt_subst

autoload -U add-zsh-hook
add-zsh-hook precmd foursight_precmd
add-zsh-hook precmd generate_emoticon

PROMPT='$user_symbol'
