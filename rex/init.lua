-- Rex config entry point. Keep plugin specs and actions in their own files,
-- like Neovim's lua/plugins and lua/config modules.
local home = os.getenv("HOME") or ""
local amber_paths = {
  home .. "/.local/share/rex/amber/amber.lua",
  "/opt/homebrew/opt/amber-rex/libexec/amber.lua",
  "/usr/local/opt/amber-rex/libexec/amber.lua",
}
local amber
for _, path in ipairs(amber_paths) do
  local ok, result = pcall(dofile, path)
  if ok then
    amber = result
    break
  end
end

if amber then
  amber.setup({
    plugins = { { import = "plugins" } },
    actions = { { import = "actions" } },
  })
else
  rex.log("warn", "Amber is not installed; loading local Rex actions without managed plugins")
  dofile(home .. "/.config/rex/actions/floats.lua")
  dofile(home .. "/.config/rex/actions/extensions.lua")
end

-- >>> leaf >>>
-- Managed by `leaf rex install`; `leaf rex uninstall` removes it.
-- plugin: f8a143427900199d
dofile(home .. "/.config/rex/plugins/leaf/init.lua").setup()
-- open: idle classic
-- <<< leaf <<<
