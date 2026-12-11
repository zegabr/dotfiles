
# custom scripts (aka modules)
# source ~/.local/_competitive.sh
source ~/.local/_bash_utils.sh
source ~/.local/_git_utils.sh
source ~/.local/_tmux_utils.sh
source ~/.local/_python_utils.sh
source ~/.local/_note_system.sh

# On macOS, load modern fzf keybindings (Omarchy loads them in /usr/share/omarchy/default/bash/init)
if [[ "$OSTYPE" == "darwin"* ]] && command -v fzf >/dev/null 2>&1; then
    eval "$(fzf --bash)"
fi

#-----------------------config files shortcuts
alias dot='cd ~/dotfiles'
alias ev='dot && v ~/.config/nvim/init.lua'

alias eb='v ~/.bashrc'
alias ea='v ~/.bash_aliases'
alias ew='v ~/.bash_aliases_work'
alias et='v ~/.tmux.conf'

alias sb='source ~/.bashrc'
alias sa='source ~/.bash_aliases'
alias sw='source ~/.bash_aliases_work'
alias st='tmux source-file ~/.tmux.conf'

bind '"\C-b":"fg\n"'
bind 'TAB:menu-complete'
bind 'set show-all-if-ambiguous on'

alias jet='$HOME/.local/bin/agy'

# Omarchy defines `alias a='omarchy-agent --inline'`; unalias it before defining
# the `a()` function so bash doesn't expand `a` into a syntax error.
unalias a 2>/dev/null || true
a ()
{
    FUNCTIONS=$(declare -f | grep "()" | awk '{print $1}' | awk '!/^_/ && !/[=;]/ && !/local/ && !/eval/ {print $0}')
    ALIASES=$(alias | awk '{print $2}' | awk -F'=' '{print $1}')
    SELECTED=$(printf '%s\n%s\n' "$FUNCTIONS" "$ALIASES" | fzf)
    echo "$SELECTED"
    eval "$SELECTED"
}
bind '"\C-p":"a\n"'


if [ -f ~/.bash_aliases_work ]; then
    . ~/.bash_aliases_work
fi
