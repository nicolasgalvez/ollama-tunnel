set -l script_dir (dirname (realpath (status filename)))

function llama --inherit-variable script_dir
    "$script_dir/llama-run.sh" $argv
end

complete -c llama -f -a "serve cli download version licenses help"
