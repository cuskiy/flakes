set -gx EDITOR vim
set -gx NH_FLAKE /home/cuskiy/Projects/tablet

# Keep these as Fish lists: exporting them flattens the paths for child shells.
set -l vendor /etc/profiles/per-user/$USER/share/fish
contains -- $vendor/vendor_functions.d $fish_function_path; or set -gp fish_function_path $vendor/vendor_functions.d
contains -- $vendor/vendor_completions.d $fish_complete_path; or set -gp fish_complete_path $vendor/vendor_completions.d

status is-interactive; or return 0
set -g fish_greeting
set -g fish_color_autosuggestion white
set -g fish_key_bindings fish_vi_key_bindings

direnv hook fish | source

function fish_user_key_bindings
    bind -M insert ctrl-f accept-autosuggestion
end
