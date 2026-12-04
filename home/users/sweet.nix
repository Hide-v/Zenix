{ pkgs, ... }:

{
  imports = [
    ../profiles/common.nix
    ../apps/modules/fish.nix
    ../apps/modules/kitty.nix
    ../apps/modules/noctalia.nix
    ../apps/modules/cursor.nix
    ../apps/modules/gpg.nix
  ];

  programs.fish = {
    enable = true;

    plugins = [
      {
        name = "fzf-fish";
        src = pkgs.fishPlugins.fzf-fish;
      }
    ];

    # 每个属性对应 ~/.config/fish/functions/<名字>.fish，内容是函数体，
    # Home Manager 会把它包进 function ... end。fish 只在调用时按需加载，
    # 所以这些生成器不会拖慢 shell 启动。
    functions = {
      # 用 fd 列出文件交给 fzf 选择，把选中的路径打印到 stdout。
      # 生成器自身只负责"输出候选"，不执行任何打开动作：
      # 补全场景里 fish 会把这些行当作候选补到命令行，
      # 快捷键场景里由调用方用 commandline 插进去。
      # 刻意不用 --height：全屏 fzf 走 alternate screen，退出后整屏恢复，
      # 不会和 fish 的提示符行抢绘制，避免插入结果被残留字符污染。
      __zenix_fzf_files = ''
        fd --type f --hidden --exclude .git --color=never \
            | fzf --ansi --layout=reverse \
                  --prompt='file> ' \
                  --preview 'bat --color=always --style=numbers --line-range=:200 -- {}' \
                  --preview-window='right,60%,border-left'
      '';

      # 场景 B 的数据源：用 rg --files 列出文件（遵循 .gitignore），
      # 比 fd 更贴合"当前仓库"的语义。
      __zenix_fzf_rg_files = ''
        rg --files --hidden --glob '!.git' --color=never \
            | fzf --ansi --layout=reverse \
                  --prompt='rg --files> ' \
                  --preview 'bat --color=always --style=numbers --line-range=:200 -- {}' \
                  --preview-window='right,60%,border-left'
      '';

      # 场景 B 的内容搜索：输出 file:line:col:text。
      # --disabled 让 fzf 不再自己过滤，输入的 query 只用于触发 reload，
      # 真正过滤由 ripgrep 完成；{q} 由 fzf 负责 shell 转义，不要自己加引号。
      __zenix_fzf_rg_lines = ''
        set -l rg_prefix 'rg --column --line-number --no-heading --color=always --smart-case --hidden --glob "!.git"'
        fzf --ansi --disabled --layout=reverse \
            --prompt='rg> ' \
            --delimiter ':' \
            --bind "start:reload:$rg_prefix {q}" \
            --bind "change:reload:sleep 0.1; $rg_prefix {q} || true" \
            --preview 'bat --color=always --style=numbers --highlight-line {2} -- {1}' \
            --preview-window='right,60%,border-left,+{2}+3/3,~3'
      '';

      # Ctrl+F 的兜底实现：把选中的文件路径插到光标处，不执行。
      # 进入 fzf 前和插入后各重绘一次：让 fish 先把当前行画干净，
      # 全屏 fzf 退出后再按最新缓冲区重绘。commandline -i 本身会把光标
      # 停在插入文本之后，不需要额外调整位置。
      __zenix_insert_fd = ''
        commandline -f repaint
        set -l file (__zenix_fzf_files)
        if test -z "$file"
            commandline -f repaint
            return
        end
        commandline -i -- (string escape -- $file)
        commandline -f repaint
      '';

      # Ctrl+G 的兜底实现：内容搜索后只取文件路径插入，行号留在预览里参考。
      __zenix_insert_rg = ''
        commandline -f repaint
        set -l line (__zenix_fzf_rg_lines)
        if test -z "$line"
            commandline -f repaint
            return
        end
        set -l parts (string split -m 1 : -- $line)
        if test -z "$parts[1]"
            commandline -f repaint
            return
        end
        commandline -i -- (string escape -- $parts[1])
        commandline -f repaint
      '';
    };

    interactiveShellInit = ''
      # ---------------------------------------------------------------------
      # Fish 补全机制
      #
      # complete -c <命令> -x -a '<生成器>'
      #   -c  指定被补全的命令名。
      #   -x  等价于 -f -r：禁用 fish 默认的路径补全，只保留下面 -a 的候选。
      #   -a  候选生成器。用户按 Tab 时 fish 在命令替换里执行这段脚本，
      #       把 stdout 的每一行当成一个候选；用户选定后 fish 把该行作为
      #       参数插入命令行。因此生成器里的 fzf 只负责挑选和输出文本，
      #       真正的执行（例如启动 nvim）仍然发生在用户按下回车之后。
      #   -n  附加条件，条件不成立时这条规则不生效，fish 退回默认补全。
      #       commandline -opc 给出当前命令行里已经完整的词（不含正在输入的
      #       这个词），commandline -ct 给出正在输入的这个词。
      #
      # 注意：`**`（递归通配符）的展开由 fish 内部完成，不是补全规则，
      # 无法用 complete 拦截；需要"在任意位置模糊选文件"时用下面的 Ctrl+F。
      # ---------------------------------------------------------------------

      # 场景 A：nvim / vim 的参数补全走 fd + fzf + bat 预览。
      # 正在输入 '-' 开头的选项时让位给 fish 的默认行为，避免弹出文件列表。
      complete -c nvim -x \
          -n 'not string match -q -- "-*" (commandline -ct)' \
          -a '(__zenix_fzf_files)'
      complete -c vim -x \
          -n 'not string match -q -- "-*" (commandline -ct)' \
          -a '(__zenix_fzf_files)'

      # 场景 B：rg 的第一个位置参数是正则模式，第二个参数起才是路径。
      # 已经敲了至少两个词（rg <模式> <Tab>）时才给出 rg --files 的模糊列表。
      complete -c rg -x \
          -n 'test (count (commandline -opc)) -ge 2' \
          -a '(__zenix_fzf_rg_files)'

      # 快捷键兜底：把选中的路径插入当前光标位置，而不是直接打开。
      # 注意这会覆盖 fish 默认的 Ctrl+F（forward-char）与 Ctrl+G。
      bind \cf __zenix_insert_fd
      bind \cg __zenix_insert_rg
    '';
  };

  # 与这个用户的首个 Home Manager 配置版本一致。
  home.stateVersion = "26.05";
}
