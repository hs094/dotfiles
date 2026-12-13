return {
  "vercel-labs/rex-tinyarms",
  main = "tinyarms",
  build = [[
    ./build.sh &&
    mkdir -p "$HOME/.local/bin" &&
    ln -sf "$AMBER_PLUGIN_DIR/dist/tinyarms" "$HOME/.local/bin/tinyarms"
  ]],
}
