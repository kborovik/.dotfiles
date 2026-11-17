# PATH and its env vars live in conf.d/00-path.fish (tool list: ~/.dotfiles/paths).
# Everything else lives here. Only large commands get a file in functions/.

set --global --export EDITOR vim
set --global --export VISUAL vim
set --global --export PAGER "less -R -F -i"
set --global --export GLAMOUR_STYLE ~/.dotfiles/glamour/glamour-custom.json
set --global --export OPENCODE_DISABLE_CLAUDE_CODE_SKILLS 1
set --global --export XERO_TEMPLATE ~/.config/xero-cli/elastify.toml

# Single source: themes/CatppuccinMacchiato.theme
# (fish loads user themes from $__fish_config_dir/themes)
fish_config theme choose CatppuccinMacchiato

# Export every KEY in ~/.secrets/env. Grok reads ${TWENTY_API_KEY} from here.
secret list --export

function gen-pass --description 'Random 16-char password in groups of four'
    gpg --gen-random --armor 1 32 | tr -d '/=+' | cut -c -16 | awk '{gsub(/(.{4})/, "&-"); sub(/-$/, ""); print}'
end

if status is-interactive

    # Key bindings: vim mode
    set --global fish_key_bindings fish_vi_key_bindings

    function fish_user_key_bindings
        bind -M insert ctrl-f accept-autosuggestion
        bind -M insert ctrl-r history-pager
        bind -M insert ctrl-p up-line
        bind -M insert ctrl-n down-line
        bind -M insert ctrl-backspace backward-kill-token
        bind -M insert alt-backspace backward-kill-path-component
        bind ctrl-backspace backward-kill-token
        bind alt-backspace backward-kill-path-component
    end

    # Prompt
    set --global __fish_git_prompt_show_informative_status true
    set --global __fish_git_prompt_showcolorhints true
    set --global __fish_git_prompt_showstashstate true
    set --global __fish_git_prompt_showuntrackedfiles true

    set --global __fish_git_prompt_char_stateseparator ' '
    set --global __fish_git_prompt_char_untrackedfiles '^'
    set --global __fish_git_prompt_char_dirtystate '!'
    set --global __fish_git_prompt_char_stagedstate '+'
    set --global __fish_git_prompt_char_invalidstate '#'
    set --global __fish_git_prompt_char_stashstate '&'

    set --global __fish_git_prompt_color_branch 8bd5ca
    set --global __fish_git_prompt_color_untrackedfiles c6a0f6
    set --global __fish_git_prompt_color_upstream 8aadf4
    set --global __fish_git_prompt_color_stashstate eed49f
    set --global __fish_git_prompt_color_cleanstate a6da95
    set --global __fish_git_prompt_color_merging c6a0f6

    function fish_prompt --description 'Write out the prompt'
        set -l last_status $status
        set -l normal (set_color normal)
        set -l status_color (set_color brgreen)
        set -l cwd_color (set_color $fish_color_cwd)
        set -l vcs_color (set_color brpurple)
        set -l prompt_status ""

        # Since we display the prompt on a new line allow the directory names to be longer.
        set -q fish_prompt_pwd_dir_length
        or set -lx fish_prompt_pwd_dir_length 0

        # Color the prompt differently when we're root
        set -l suffix '❯'
        if functions -q fish_is_root_user; and fish_is_root_user
            if set -q fish_color_cwd_root
                set cwd_color (set_color $fish_color_cwd_root)
            end
            set suffix '#'
        end

        # Color the prompt in red on error
        if test $last_status -ne 0
            set status_color (set_color $fish_color_error)
            set prompt_status $status_color "[" $last_status "]" $normal
        end

        echo -s (prompt_login) ' ' $cwd_color (prompt_pwd) $vcs_color (fish_vcs_prompt) $normal ' ' $prompt_status
        echo -n -s $status_color $suffix ' ' $normal

        history merge
    end

    # Catppuccin Macchiato palette for `glo`/`gloa` git log format
    set --global __fish_git_log_color_hash b7bdf8 # Lavender
    set --global __fish_git_log_color_decorate eed49f # Yellow
    set --global __fish_git_log_color_date b8c0e0 # Subtext1
    set --global __fish_git_log_color_author 7dc4e4 # Sapphire
    set --global __fish_git_log_color_subject cad3f5 # Text

    # Wrappers (functions so args append and non-interactive agents can call them too
    # if this block is ever moved outside is-interactive)
    function gaa --description 'git add --all'
        git add --all $argv
    end
    function gc --description 'git commit'
        git commit $argv
    end
    function gd --description 'git difftool'
        git difftool $argv
    end
    function gs --description 'git difftool --staged'
        git difftool --staged $argv
    end
    function gl --description 'git fetch --prune --prune-tags --all --tags'
        git fetch --prune --prune-tags --all --tags $argv
    end
    function gk --description 'git pull --prune --all --tags'
        git pull --prune --all --tags $argv
    end
    function glo --description 'git log (pretty, colored)'
        git log --pretty=format:"%C(#$__fish_git_log_color_hash)%h %C(#$__fish_git_log_color_decorate)%d%Creset %C(#$__fish_git_log_color_date)(%cr)%Creset %C(#$__fish_git_log_color_author)%an %Creset %C(#$__fish_git_log_color_subject)%s" $argv
    end
    function gloa --description 'git log --graph --all (pretty, colored)'
        git log --graph --all --pretty=format:"%C(#$__fish_git_log_color_hash)%h %C(#$__fish_git_log_color_decorate)%d%Creset %C(#$__fish_git_log_color_date)(%cr)%Creset %C(#$__fish_git_log_color_author)%an %Creset %C(#$__fish_git_log_color_subject)%s" $argv
    end
    function gp --description 'git push'
        git push $argv
    end
    function gst --description 'git status'
        git status $argv
    end

    function la --description 'ls -ha'
        ls -ha $argv
    end
    function ll --description 'ls -hlF'
        ls -hlF $argv
    end
    function tree --description 'tree -C'
        command tree -C $argv
    end

    if type -q -f shred
        function shred --description 'shred -ufv'
            command shred -ufv $argv
        end
    end

    if test (uname) = Darwin
        if test -x $HOMEBREW_PREFIX/bin/gln
            function ln --description 'GNU ln replacement'
                $HOMEBREW_PREFIX/bin/gln $argv
            end
        end

        function top --description 'top with custom stats columns'
            command top -stats command,cpu,time,mem,state,user $argv
        end
    end

    # Completions for Click-based CLIs. They all speak one protocol:
    # _<NAME>_COMPLETE=fish_complete prints "type,value" lines.
    function __click_complete --argument-names cmd
        set -l var _(string upper -- $cmd | string replace --all -- - _)_COMPLETE
        for completion in (env $var=fish_complete COMP_WORDS=(commandline -cp) COMP_CWORD=(commandline -t) $cmd)
            set -l metadata (string split "," $completion)
            switch $metadata[1]
                case dir
                    __fish_complete_directories $metadata[2]
                case file
                    __fish_complete_path $metadata[2]
                case plain
                    echo $metadata[2]
            end
        end
    end
    for cmd in acu acu-walk mailpilot talos
        complete --no-files --command $cmd --arguments "(__click_complete $cmd)"
    end

end
