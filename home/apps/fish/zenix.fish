fish_add_path --global --move "$HOME/.pi/agent/bin" "$HOME/.local/bin"

if not status is-interactive
    return
end

set -g fish_greeting
set -gx EDITOR code
if isatty stdin
    set -gx GPG_TTY (tty)
end

starship init fish | source
zoxide init fish | source

alias c 'clear'
alias l 'eza -xh --icons=auto'
alias la 'eza -la --icons=auto --color-scale --group-directories-first'
alias ls 'eza -x --icons=auto'
alias ll 'eza -xha --icons=auto --sort=name --group-directories-first'
alias ld 'eza -xhD --icons=auto'
alias lt 'eza --icons=auto --tree'
alias vc 'code'

alias .. 'cd ..'
alias ... 'cd ../..'
alias .3 'cd ../../..'
alias .4 'cd ../../../..'
alias .5 'cd ../../../../..'
alias mkdir 'mkdir -p'

function nvim --wraps nvim
    if set -q KITTY_WINDOW_ID; and isatty stdin; and isatty stdout
        "$__fish_config_dir/../kitty/kitty.sh" $argv
    else
        command nvim $argv
    end
end
alias vim 'nvim'
alias v 'nvim'
alias he 'hx'
alias lg 'lazygit'

function ne --wraps neovide
    neovide $argv &
end

function fastfetch --wraps fastfetch
    if set -q KITTY_WINDOW_ID; and isatty stdout
        command fastfetch --logo-type kitty $argv
    else
        command fastfetch $argv
    end
end
