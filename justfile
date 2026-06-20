set dotenv-load

output := "bf"
build_dir := "build"

build:
    mkdir -p {{build_dir}}
    $SAYA main.saya -o {{build_dir}}/main.ssa
    qbe {{build_dir}}/main.ssa -o {{build_dir}}/main.s
    cc {{build_dir}}/main.s -o {{build_dir}}/{{output}} -ggdb -fsanitize=address

run file: build
    ./{{build_dir}}/{{output}} {{file}}

test: build
    #!/usr/bin/env sh
    set -eu

    for bf in tests/*.b; do
        base="${bf%.b}"

        printf '%s ... ' "$bf"

        if [ -f "$base.in" ]; then
            output=$(./{{build_dir}}/{{output}} "$bf" < "$base.in")
        else
            output=$(./{{build_dir}}/{{output}} "$bf")
        fi

        if diff_out=$(printf "%s" "$output" | diff "$base.out" -); then
            echo PASS
        else
            echo FAIL
            printf '%s\n' "$diff_out"
        fi
    done

clean:
    rm -rf {{build_dir}}
