fish_add_path --global --move "$HOME/.pi/agent/bin" "$HOME/.local/bin"

if not status is-interactive
    return
end

set -g fish_greeting
set -gx EDITOR code
if isatty stdin
    set -gx GPG_TTY (tty)
end

# 向 gpg-agent 预填私钥口令，供 pass 和 GCM 在非交互场景解密。
# 口令文件是本地机密（0600），不入库；文件不存在时静默跳过。
if command -q gpg-preset-passphrase; and test -r ~/.config/gpg/passphrase
    for grip in (gpg --batch --with-colons --with-keygrip -K 2>/dev/null |
            string match -r '^grp:::::::::([0-9A-F]+):' --groups-only)
        gpg-preset-passphrase --preset $grip <~/.config/gpg/passphrase >/dev/null 2>&1
    end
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

function zr --description 'Use nh to rebuild a zenix NixOS configuration'
    set -l action $argv[1]
    switch "$action"
        case switch test boot
            set -e argv[1]
        case '' -h --help
            echo '用法: zr <switch|test|boot> [l|laptop|d|desktop] [nh 参数...]'
            return 0
        case '*'
            printf '未知操作: %s。运行 zr --help 查看用法。\n' "$action" >&2
            return 2
    end

    set -l flake_host laptop
    switch "$argv[1]"
        case l laptop
            set -e argv[1]
        case d desktop
            set flake_host desktop
            set -e argv[1]
        case '' '-*'
        case '*'
            printf '未知主机: %s。运行 zr --help 查看用法。\n' "$argv[1]" >&2
            return 2
    end

    command nh os $action --hostname $flake_host "$HOME/zenix" $argv
end
