set -l script_dir (cd (dirname (status filename)); and pwd)

function llama
    $script_dir/llama-run.sh $argv
end

complete -c llama -f -a "serve cli download version licenses help"
