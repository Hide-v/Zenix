set -euo pipefail

repo=https://github.com/Hide-v/astronvim.git
config_home=${XDG_CONFIG_HOME:-$HOME/.config}
state_dir=${XDG_STATE_HOME:-$HOME/.local/state}/astronvim
config_dir=$config_home/nvim
export GIT_TERMINAL_PROMPT=0
unset NVIM_APPNAME LAZY

mkdir -p -- "$config_home" "$state_dir"
exec 9>"$state_dir/install.lock"
flock 9

if [[ ! -L "$config_dir" && -e "$config_dir/.git" ]] &&
    [[ $(git -C "$config_dir" config --get remote.origin.url) == "$repo" ]]; then
    git -C "$config_dir" fetch origin
    git -C "$config_dir" checkout main
    git -C "$config_dir" reset --hard origin/main
else
    staging=$(mktemp -d "$config_home/.astronvim.XXXXXX")
    trap 'rmdir "$staging" 2>/dev/null || rm -rf -- "$staging"' EXIT
    git clone --branch main "$repo" "$staging/nvim"
    if [[ -e "$config_dir" || -L "$config_dir" ]]; then
        backup="$config_dir.bak.$(date +%Y%m%dT%H%M%S%N)"
        mv -T -- "$config_dir" "$backup"
        printf 'Previous Neovim config saved to %s\n' "$backup"
    fi
    mv -T -- "$staging/nvim" "$config_dir"
fi

cd -- "$config_dir"
nvim -u "$config_dir/init.lua" --headless '+Lazy! sync' \
    '+lua
        local ok, config = pcall(require, "lazy.core.config")
        if not ok or not config.plugins.AstroNvim then
            vim.api.nvim_err_writeln("AstroNvim did not load")
            vim.cmd.cquit()
        end
        local has_errors = require("lazy.core.plugin").has_errors
        for _, plugin in pairs(config.plugins) do
            if not plugin._.installed or has_errors(plugin) then
                vim.api.nvim_err_writeln(plugin.name .. " failed to install")
                vim.cmd.cquit()
            end
        end' \
    +qa </dev/null

touch -- "$state_dir/installed"
