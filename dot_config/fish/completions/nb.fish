# nb 付属の補完（サブコマンド・ノートブック名）を読み込んだうえで、
# フォルダ・ノートのパス補完を足す。
#   nb private:採/<Tab>       → private:採用/
#   nb private:ls 採用/<Tab>  → 採用/テンプレート/ 採用/面接ログ/

for dir in $__fish_vendor_completionsdirs /opt/homebrew/share/fish/vendor_completions.d
    if test -f $dir/nb.fish
        source $dir/nb.fish
        break
    end
end

# 引数 1 つ目に `<notebook>:` があればそのノートブック、なければ現在のノートブック
function __nb_complete_notebook
    set -l nb_dir $HOME/.nb
    set -q NB_DIR; and set nb_dir $NB_DIR

    set -l args (commandline -opc)
    for arg in $args[2..-1]
        if string match -qr '^[^/:]+:' -- $arg
            string split -m1 : -- $arg | head -1
            return
        end
    end
    test -f $nb_dir/.current; and cat $nb_dir/.current
end

function __nb_complete_paths
    set -l nb_dir $HOME/.nb
    set -q NB_DIR; and set nb_dir $NB_DIR

    set -l token (commandline -ct)
    set -l prefix ''
    set -l notebook
    set -l rel $token

    if string match -qr '^[^/:]+:' -- $token
        set -l parts (string split -m1 : -- $token)
        set notebook $parts[1]
        set prefix $notebook:
        set rel $parts[2]
    else
        set notebook (__nb_complete_notebook)
    end

    set -l root $nb_dir/$notebook
    test -n "$notebook" -a -d $root; or return

    # 入力途中のパスを「フォルダ部分」と「名前の書きかけ」に分ける
    set -l sub ''
    string match -q '*/*' -- $rel; and set sub (string replace -r '[^/]*$' '' -- $rel)

    for entry in $root/$sub*
        set -l name (string replace -- $root/ '' $entry)
        if test -d $entry
            echo $prefix$name/
        else
            echo $prefix$name
        end
    end
end

complete -c nb -f -a '(__nb_complete_paths)'
