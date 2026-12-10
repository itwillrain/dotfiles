function interview --description '面接ログをテンプレートから作って nb で開く'
    if test (count $argv) -lt 1
        echo 'usage: interview <名前> [1|新卒|2|intern]  (省略時は 1 = 一次面接（中途）)' >&2
        return 1
    end

    set -l name $argv[1]
    string match -q '*さん' -- $name; or set name {$name}さん

    set -l kind 1
    test (count $argv) -ge 2; and set kind $argv[2]

    switch $kind
        case 1 中途
            set template 一次面接（中途）.md
        case 新卒
            set template 一次面接（新卒）.md
        case 2
            set template 2次面接.md
        case intern
            set template インターン面接.md
        case '*'
            echo "interview: 種別は 1 / 新卒 / 2 / intern のどれか: $kind" >&2
            return 1
    end

    set -l note private:採用/面接ログ/$name.md

    if not nb show $note --path >/dev/null 2>&1
        set -l dir (nb notebooks show private --path)/採用/テンプレート
        nb add $note --template $dir/$template >/dev/null
        or return
    end

    nb edit $note
end
