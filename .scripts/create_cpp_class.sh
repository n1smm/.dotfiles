#!/usr/bin/env bash

set -euo pipefail

usage() {
    echo "Usage: $(basename "$0") [subdir/]<ClassName> [project-dir]"
    echo
    echo "Creates src/<subdir>/<ClassName>.cpp and includes/<subdir>/<ClassName>.hpp"
    echo "from the templates in templates/. Missing src/ and includes/ subdirectories"
    echo "are created as needed, and the source is appended to FILES_SRCS in the"
    echo "project Makefile (when one exists)."
    echo
    echo "Examples:"
    echo "  $(basename "$0") Foo                    # src/Foo.cpp, includes/Foo.hpp"
    echo "  $(basename "$0") utils/Foo              # src/utils/Foo.cpp, includes/utils/Foo.hpp"
    echo "  $(basename "$0") a/b/Foo ~/my_project   # nested subdirs, in ~/my_project"
    echo
    echo "A leading src/ or includes/ prefix is accepted and ignored:"
    echo "  $(basename "$0") src/utils/Foo          # same as 'utils/Foo'"
    exit 1
}

if [[ $# -lt 1 || $# -gt 2 || -z $1 ]]; then
    usage
fi

class_path=$1

# Accept an optional leading src/ or includes/ prefix so that
# 'src/utils/Foo' and 'includes/utils/Foo' mean the same as 'utils/Foo'.
case $class_path in
    src/*)      class_path=${class_path#src/} ;;
    includes/*) class_path=${class_path#includes/} ;;
    src|includes)
        echo "Error: '$class_path' is a directory, expected <ClassName> or <subdir>/<ClassName>" >&2
        usage
        ;;
esac

# Split into the subdirectory path and the class name.
name=${class_path##*/}
subdir=${class_path%/*}
if [[ $subdir == "$class_path" ]]; then
    subdir=
fi

# Only allow valid C++ identifiers so the class name is safe to use in
# filenames, the header guard, and sed substitutions.
if [[ ! $name =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
    echo "Error: '$name' is not a valid C++ class name" >&2
    usage
fi

# Validate the subdirectory path, if one was given.
if [[ -n $subdir ]]; then
    if [[ $subdir == /* ]]; then
        echo "Error: subdirectory path must be relative, got '$subdir'" >&2
        usage
    fi
    rest=$subdir
    while :; do
        seg=${rest%%/*}
        if [[ -z $seg || $seg == . || $seg == .. || ! $seg =~ ^[A-Za-z0-9_.-]+$ ]]; then
            echo "Error: invalid subdirectory '$subdir' (bad path segment '$seg')" >&2
            usage
        fi
        [[ $rest == */* ]] || break
        rest=${rest#*/}
    done
fi

if [[ $# -eq 2 ]]; then
    project_dir=$(realpath -m -- "$2")
else
    project_dir=$PWD
fi

if [[ ! -d $project_dir ]]; then
    echo "Error: project directory '$project_dir' does not exist" >&2
    exit 1
fi

script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
templates_dir="$script_dir/templates"

rel_subdir=${subdir:+"$subdir"/}
src_file="$project_dir/src/$rel_subdir$name.cpp"
hpp_file="$project_dir/includes/$rel_subdir$name.hpp"
header_file="$rel_subdir$name.hpp"
src_entry="src/$rel_subdir$name.cpp"

# Never overwrite existing files.
if [[ -e $src_file ]]; then
    echo "Error: '$src_file' already exists" >&2
    exit 1
fi
if [[ -e $hpp_file ]]; then
    echo "Error: '$hpp_file' already exists" >&2
    exit 1
fi

# Make sure the class directories exist in both src/ and includes/.
# mkdir -p creates any missing intermediate directories too.
for d in "$(dirname "$src_file")" "$(dirname "$hpp_file")"; do
    if [[ -e $d && ! -d $d ]]; then
        echo "Error: '$d' exists and is not a directory" >&2
        exit 1
    fi
done
mkdir -p "$(dirname "$src_file")" "$(dirname "$hpp_file")"

# Build the include guard from subdir + class name: UTILS_FOO_HPP
guard_path=$name
if [[ -n $subdir ]]; then
    guard_path="$subdir/$name"
fi
guard=$(printf '%s' "$guard_path" | tr -c '[:alnum:]' '_' | tr '[:lower:]' '[:upper:]')
guard="${guard}_HPP"

for tpl in "$templates_dir/class.hpp.tpl" "$templates_dir/class.cpp.tpl"; do
    if [[ ! -f $tpl ]]; then
        echo "Error: missing template '$tpl'" >&2
        exit 1
    fi
done

# NOTE: '|' is used as the sed delimiter for HEADER_FILE because it may
# contain '/' when the class lives in a subdirectory.
sed -e "s/{{CLASS_NAME}}/$name/g" \
    -e "s/{{HEADER_GUARD}}/$guard/g" \
    -e "s|{{HEADER_FILE}}|$header_file|g" \
    "$templates_dir/class.hpp.tpl" > "$hpp_file"

sed -e "s/{{CLASS_NAME}}/$name/g" \
    -e "s/{{HEADER_GUARD}}/$guard/g" \
    -e "s|{{HEADER_FILE}}|$header_file|g" \
    "$templates_dir/class.cpp.tpl" > "$src_file"

echo "Created $hpp_file"
echo "Created $src_file"

# Register the new source in the project Makefile, if present.
makefile="$project_dir/Makefile"
if [[ -f $makefile ]]; then
    if grep -Fq "$src_entry" "$makefile"; then
        echo "Note: '$src_entry' is already listed in $makefile"
    else
        awk -v src="$src_entry" '
            /^FILES_SRCS =/ {
                line = $0
                sub(/[ \t]+$/, "", line)
                if (line == "FILES_SRCS =") {
                    line = "FILES_SRCS = " src
                } else {
                    line = line " " src
                }
                print line
                next
            }
            { print }
        ' "$makefile" > "$makefile.tmp"
        if cmp -s "$makefile" "$makefile.tmp"; then
            rm -f "$makefile.tmp"
            echo "Warning: no FILES_SRCS line found in $makefile; add '$src_entry' manually"
        else
            mv "$makefile.tmp" "$makefile"
            echo "Added '$src_entry' to FILES_SRCS in $makefile"
        fi
    fi
else
    echo "Warning: no Makefile in '$project_dir'; add '$src_entry' to FILES_SRCS manually"
fi
