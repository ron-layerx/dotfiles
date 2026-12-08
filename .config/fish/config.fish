# paths

fish_add_path \
    $HOME/.cargo/bin \
    $HOME/.local/bin \
    $HOME/.local/share/bob/nvim-bin \
    /opt/homebrew/opt/rustup/bin

set config_dir (status dirname)
source "$config_dir/functions.fish"
source "$config_dir/aliases.fish"
source "$config_dir/variables.fish"

set -l local_config ~/config.fish
if test -r $local_config
    source $local_config
end

# fnm env costs a process start (~260ms on the work mac, see `time /usr/bin/true`) and can't be cached
# (it creates a per-shell dir), so start on fnm's default node and load fnm only on the first cd into a dir
# that fnm's own autoload hook would react to.
if command -vq fnm
    fish_add_path -gPm ~/.local/share/fnm/aliases/default/bin # front of $PATH, like fnm env does
    function __fnm_lazy_load --on-variable PWD
        status is-command-substitution; and return
        test -f .node-version -o -f .nvmrc -o -f package.json; or return
        functions -e __fnm_lazy_load
        fnm env --use-on-cd --log-level quiet --shell fish | source
        _fnm_autoload_hook # fnm's hook missed this cd, since it didn't exist yet
    end
end

if status is-interactive
    set fish_greeting # disable welcome message
    set fish_prompt_pwd_dir_length 1
    set fish_prompt_pwd_full_dirs 2

    # fish_vi_key_bindings runs `seq 1 9` twice; each external process costs ~260ms on the work mac,
    # so shadow seq with a builtin-only version just for this call (bindings come out identical).
    function seq
        set -l i $argv[1]
        while test $i -le $argv[-1]
            echo $i
            set i (math $i + 1)
        end
    end
    fish_vi_key_bindings
    functions -e seq

    # generate once & cache
    if command -vq zoxide
        set -l zoxide_init $__fish_user_data_dir/zoxide-init.fish
        test -e $zoxide_init; or zoxide init fish >$zoxide_init
        source $zoxide_init
    end
    set -l completions $config_dir/completions
    if command -vq jj; and not test -e $completions/jj.fish
        COMPLETE=fish jj >$completions/jj.fish
    end
    if command -vq bob; and not test -e $completions/bob.fish
        bob complete fish >$completions/bob.fish
    end

    function __update_theme --on-event fish_prompt
        switch (ron-theme-get) # a fish function (functions/), so no process per prompt
            case light
                source "$config_dir/themes/nor-light.fish"
            case '*'
                source "$config_dir/themes/nor-dark.fish"
        end
    end

    if ! functions --query fisher
        curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source
        fisher update
    end
end
