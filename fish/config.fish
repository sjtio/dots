set fish_greeting ""

if functions -q fzf_key_bindings
    fzf_key_bindings
end


command -q bat && alias cat "bat --theme=gruvbox-dark --"
command -q batcat && alias batcat "bat --theme=gruvbox-dark --"
command -q nvim && alias vim "nvim"
alias diff "diff --color=auto"
alias mkdir "mkdir -p"
alias chmod='chmod --preserve-root -v'
alias chown='chown --preserve-root -v'
alias rm "rm --preserve-root -vi"
alias mv "mv -vi"
alias cp "cp -vi"

if command -q exa
    alias l  "EXA_ICON_SPACING=2 exa --tree --level=1 --git --icons --all"
    alias ll "EXA_ICON_SPACING=2 exa --tree --level=2 --git --icons --all"
    alias la "EXA_ICON_SPACING=2 exa --long --git --icons --all"
else
    alias l "ls --color=always -AlFh --time-style=+"
end

abbr -a e "exit"
abbr -a g "git"
abbr -a v "vim"
abbr -a h "helix"
abbr -a hx "helix"
abbr -a ... "../../"
abbr -a .... "../../../"
abbr -a ..... "../../../../"
alias vimdiff="nvim -d"

set __fish_git_prompt_show_informative_status 1
set __fish_git_prompt_showcolorhints 1
set __fish_git_prompt_showupstream auto

function fish_prompt

        set -l last_status $status

        if test $last_status -ne 0
            printf "%s" (set_color red) "$last_status" (set_color normal)
            echo
        end

        printf '╭╴'

        if not set -q VIRTUAL_ENV_DISABLE_PROMPT
                set -g VIRTUAL_ENV_DISABLE_PROMPT true
        end
        set_color yellow
        printf '%s' $USER
        set_color normal
        printf '@'

        set_color magenta
        echo -n (prompt_hostname)
        set_color normal
        printf ' ╶─╴ '

        set_color $fish_color_cwd
        printf '%s' (prompt_pwd --full-length-dirs 2 --dir-length 3)
        set_color normal

        printf ' %s' (fish_git_prompt)

        if test -n "$VIRTUAL_ENV"
                printf " %s" (set_color blue)(basename $VIRTUAL_ENV)(set_color normal)
        end

        echo
        printf '╰» '
        set_color normal
end

if status is-interactive
    if test "$PWD" = "$HOME" -a -d ~/library
        cd ~/library
    end
end
