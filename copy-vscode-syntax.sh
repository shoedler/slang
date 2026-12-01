cwd=$(pwd)
mkdir -p "$USERPROFILE/.vscode/extensions/slang-syntax"
cp -rf "$cwd/syntax/vscode-slang-syntax/." "$USERPROFILE/.vscode/extensions/slang-syntax/"
