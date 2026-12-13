#!/bin/sh

alias t='tmux attach -t base || tmux new -s base'

# tmux color fix
[[ $TMUX != "" ]] && export TERM="screen-256color"

_remove_empty_trailing_lines() {
    # BSD sed (macOS) requires an explicit backup suffix for -i; GNU sed doesn't.
    if [[ "$OSTYPE" == "darwin"* ]]; then
        sed -i '' -e ':a' -e '/^\n*$/{$d;N;};/\n$/ba' "$1"
    else
        sed -i -e ':a' -e '/^\n*$/{$d;N;};/\n$/ba' "$1"
    fi
}


_tmux_open_scrollback_on_nvim() {
    tmux capture-pane -pS -10000 > ~/.tmux_scrollback_temp && _remove_empty_trailing_lines ~/.tmux_scrollback_temp && nvim -c "$" ~/.tmux_scrollback_temp && rm ~/.tmux_scrollback_temp
}
bind '"\C-n":"_tmux_open_scrollback_on_nvim\n"'


mkdir -p ~/work/test ~/personal/test
_tmux_sessionizer() {
    CURR_DIR=$(pwd)

    if [[ $# -eq 1 ]]; then
        selected=$1
    else
        selected=$(find \
            ~/ \
            ~/work \
            ~/work/test \
            ~/personal \
            ~/personal/test \
            -mindepth 1 \
            -maxdepth 1 \
            -type d \
            | fzf)
    fi

    if [[ -z $selected ]]; then
        return 0
    fi

    # tmux replaces '.' and ':' in session names with '_' and treats them as
    # window/pane separators in -t targets, so sanitize the session name and
    # use exact-match targets ("=...").
    selected_name=$(printf '%s' "$selected" | tr '.:' '__')

    tmux_running=$(pgrep tmux)
    if [[ -z $TMUX ]] && [[ -z $tmux_running ]]; then
        tmux new-session -s "$selected_name" -c "$selected" -e "PROJECT=$selected"
        return 0
    fi

    if ! tmux has-session -t "=$selected_name" 2> /dev/null; then
        tmux new-session -ds "$selected_name" -c "$selected" -e "PROJECT=$selected"
    fi

    if [[ -z $TMUX ]]; then
        tmux attach-session -t "=$selected_name"
    else
        tmux switch-client -t "=$selected_name"
    fi

    cd "$CURR_DIR"
}
bind '"\C-f":"_tmux_sessionizer\n"'

if ! [ -z "$PROJECT" ]; then
  cd $PROJECT
fi
