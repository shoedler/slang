#!/usr/bin/env bash
# Builds the slang tree-sitter grammar to wasm and installs this extension into the local Zed installation.
# Run once per machine and after changing grammar.js or the queries. Restart Zed (or run "zed: reload extensions") afterwards.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
grammar_dir="$here/grammar"

case "$(uname -s)" in
  MINGW* | MSYS* | CYGWIN*) zed_ext_dir="$LOCALAPPDATA/Zed/extensions/installed" ;;
  Darwin) zed_ext_dir="$HOME/Library/Application Support/Zed/extensions/installed" ;;
  *) zed_ext_dir="${XDG_DATA_HOME:-$HOME/.local/share}/zed/extensions/installed" ;;
esac
target="$zed_ext_dir/slanglang"

echo "Generating parser..."
ts="npx -y tree-sitter-cli@0.27.2"
(cd "$grammar_dir" && $ts generate --abi 14)

echo "Building wasm..."
wasm="$(mktemp -d)/slangscript.wasm"
(cd "$grammar_dir" && $ts build --wasm -o "$wasm")

echo "Installing to $target"
rm -rf "$target" "$zed_ext_dir/slang" "$zed_ext_dir/slangscript"  # old ids ("slang" clashes with the registry's Slang shader extension)
mkdir -p "$target/grammars"
cp "$here/extension.toml" "$target/"
cp -r "$here/languages" "$target/"
cp "$wasm" "$target/grammars/slangscript.wasm"
echo "Done. Restart Zed or run 'zed: reload extensions'."
