set -l script_dir (dirname (realpath (status filename)))

function llama-server --inherit-variable script_dir
    "$script_dir/llama-server-run.sh" $argv
end
