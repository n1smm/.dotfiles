#!/usr/bin/env bash

if [[ $# -ne 1 || -z $1 ]]; then
    echo "Usage: $(basename "$0") <project-dir>"
    exit 1
fi

dir=$1

# Resolve the target path (handles absolute paths, '..', trailing slashes)
curr_dir=$(realpath -m -- "$dir")
name=$(basename -- "$curr_dir")

echo "Path is: $curr_dir"

if [[ -d $curr_dir ]]; then
    echo "already existing dir"
    exit 1
elif [[ -e $curr_dir ]]; then
    echo "a file exists with this name"
    exit 1
fi

mkdir -p "$curr_dir" "$curr_dir/src" "$curr_dir/includes" "$curr_dir/external"

# Copy the Makefile template and fill in project-specific values
script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
awk -v n="$name" '
/^ROOT_NAME \?=/ { print "ROOT_NAME ?= " n; next }
/^FILES_SRCS =/  { print "FILES_SRCS = src/main.cpp"; next }
/^EXECUTABLE =/  { print "EXECUTABLE = " n; next }
{ print }
' "$script_dir/templates/Makefile" > "$curr_dir/Makefile"

# Header with the standard C++/C library includes ready to use
# (comment out any line you do not need)
guard=$(printf '%s' "$name" | tr -c '[:alnum:]' '_' | tr '[:lower:]' '[:upper:]')
cat > "$curr_dir/includes/$name.h" <<EOF
#ifndef ${guard}_H
#define ${guard}_H

/* ------------------------------------------------------------------ */
/* C++ standard library                                               */
/* ------------------------------------------------------------------ */
#include <iostream>
#include <iomanip>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
#include <list>
#include <deque>
#include <map>
#include <set>
#include <unordered_map>
#include <unordered_set>
#include <algorithm>
#include <iterator>
#include <numeric>
#include <memory>
#include <utility>
#include <functional>
#include <stdexcept>
#include <exception>
#include <limits>

/* ------------------------------------------------------------------ */
/* C standard library                                                 */
/* ------------------------------------------------------------------ */
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <cmath>
#include <cctype>
#include <climits>
#include <cfloat>
#include <ctime>
#include <cstdint>
#include <cstddef>

#endif
EOF

# Functional main that includes the project header
cat > "$curr_dir/src/main.cpp" <<EOF
#include "$name.h"

int main() {
    std::cout << "Hello from $name!" << std::endl;
    return 0;
}
EOF

# clangd config so the LSP finds the project headers and the C++ standard library
cat > "$curr_dir/.clangd" <<EOF
CompileFlags:
  Compiler: g++
  Add:
    - -std=c++17
    - -Iincludes
    - --gcc-install-dir=/usr/lib/gcc/x86_64-linux-gnu/13
EOF

echo "Created $curr_dir with Makefile, src/main.cpp, includes/, external/, .clangd"
