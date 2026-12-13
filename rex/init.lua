
-- ============================================================================
-- Rex configuration
-- ============================================================================

local TERMINAL = "com.superlogical.terminal"

local HOME = os.getenv("HOME") or ""
local CONFIG = os.getenv("XDG_CONFIG_HOME")

if not CONFIG or CONFIG == "" then
  CONFIG = HOME .. "/.config"
end

local BOUNDS = {
  float  = { 0.06, 0.06, 0.88, 0.88 },
  drawer = { 0.60, 0.00, 0.40, 1.00 },
}

-- ============================================================================
-- Utilities
-- ============================================================================

local function checked(result, err)
  if err ~= nil then
    error(err, 0)
  end
  return result
end

local function shell(command)
  return {
    "zsh",
    "-lc",
    'export PATH="$HOME/.local/bin:$PATH"; exec ' .. command,
  }
end

local function find_window(view, block_id)
  local active

  for _, window in ipairs(view.windows) do
    if window.window_id == view.active_window_id then
      active = window
    end

    for _, layer in ipairs(window.layers) do
      for _, block in ipairs(layer.blocks) do
        if block.block_id == block_id then
          return window
        end
      end
    end
  end

  return active
end

local function find_float(window, label)
  for _, layer in ipairs(window.layers) do
    if layer.kind ~= "tiled" then
      for _, block in ipairs(layer.blocks) do
        if block.label == label then
          return layer
        end
      end
    end
  end
end

local function find_block(label)
  local list = checked(rex.session.list_blocks{})

  for _, block in ipairs(list.blocks) do
    if block.label == label then
      return block
    end
  end
end

local function find_anchor(window, preferred)
  local fallback

  for _, layer in ipairs(window.layers) do
    if layer.kind == "tiled" then
      for _, block in ipairs(layer.blocks) do
        fallback = fallback or block.block_id

        if block.block_id == preferred then
          return preferred
        end
      end
    end
  end

  return fallback
end

-- ============================================================================
-- Working directory and Git
-- ============================================================================

local function cwd(block_id)
  if not block_id then
    return nil
  end

  local process = rex.block.call(TERMINAL, "process", {
    block_id = block_id,
  })

  return process
    and process.foreground
    and process.foreground.cwd
end

local function git_root(dir)
  if not dir then
    return nil
  end

  local result = rex.exec(
    { "git", "rev-parse", "--show-toplevel" },
    { cwd = dir, timeout = 5 }
  )

  if not result or not result.ok then
    return nil
  end

  local root = result.stdout:gsub("%s+$", "")

  return root ~= "" and root or nil
end

local function resolve_directory(block_id, tool)
  local dir = cwd(block_id)

  if not tool.repo_root and not tool.requires_repo then
    return dir
  end

  local root = git_root(dir)

  if not root and tool.requires_repo then
    error(
      "Not in a Git repository: " .. (dir or "unknown directory"),
      0
    )
  end

  return root or dir
end

-- ============================================================================
-- Floating panes
-- ============================================================================

local function create_float(window, ctx, tool)
  local layout = rex.layout.block{
    flavor = TERMINAL .. ".shell",
    options = {
      command = tool.command,
      cwd = resolve_directory(ctx.block_id, tool),
    },
  }

  layout.block.label = tool.label

  checked(rex.session.new_layer{
    window_id = window.window_id,
    bounds = tool.bounds or BOUNDS.float,
    layout = layout,
    focus = true,
  })
end

local function toggle_transient(window, ctx, tool)
  local existing = find_float(window, tool.label)

  if existing then
    checked(rex.session.close_layer{
      layer_id = existing.layer_id,
    })
    return
  end

  create_float(window, ctx, tool)
end

local function toggle_persistent(window, ctx, tool)
  local existing = find_block(tool.label)

  if not existing then
    create_float(window, ctx, tool)
    return
  end

  -- Hide the float without terminating its process.
  if existing.placement == "placed"
    and existing.window_id == window.window_id
  then
    checked(rex.session.detach_block{
      block_id = existing.block_id,
    })
    return
  end

  -- Reattach the existing process to the current window.
  local anchor = find_anchor(window, ctx.block_id)

  if not anchor then
    error("No tiled pane available for " .. tool.label, 0)
  end

  checked(rex.session.move_block{
    block_id = existing.block_id,
    anchor_block_id = anchor,
  })

  checked(rex.session.float_block{
    block_id = existing.block_id,
    bounds = tool.bounds or BOUNDS.float,
  })

  checked(rex.session.focus_block{
    block_id = existing.block_id,
  })
end

-- ============================================================================
-- Action registration
-- ============================================================================

local function register_tool(tool)
  rex.action{
    name = tool.name,
    title = "Toggle " .. tool.title,
    description = tool.persistent
      and ("Show or hide " .. tool.title .. " without terminating it.")
      or ("Open or close " .. tool.title .. "."),

    run = function(ctx)
      local view = checked(rex.session.view{})
      local window = find_window(view, ctx.block_id)

      if not window then
        error("No window available for " .. tool.label, 0)
      end

      if tool.persistent then
        toggle_persistent(window, ctx, tool)
      else
        toggle_transient(window, ctx, tool)
      end
    end,
  }

  rex.bind(tool.key, tool.name)
end

-- ============================================================================
-- Tool definitions
-- ============================================================================

local TOOLS = {
  {
    name = "lazygit_float",
    title = "Lazygit Float",
    label = "lazygit",
    key = "cmd+g",
    command = { "lazygit" },
    repo_root = true,
  },
  {
    name = "zen_octo_float",
    title = "Zen Octo Float",
    label = "zen-octo",
    key = "cmd+o",
    command = shell("zen-octo"),
    persistent = true,
    repo_root = true,
  },
  {
    name = "zen_review_float",
    title = "Zen Review Float",
    label = "zen-review",
    key = "cmd+r",
    command = shell("zen-review"),
    repo_root = true,
    requires_repo = true,
  },
  {
    name = "scratch_drawer",
    title = "Scratch Drawer",
    label = "scratch",
    key = "cmd+\\",
    bounds = BOUNDS.drawer,
    persistent = true,
  },
  {
    name = "nvim_float",
    title = "Neovim Float",
    label = "nvim",
    key = "cmd+e",
    command = { "nvim" },
    persistent = true,
    repo_root = true,
  },
}

for _, tool in ipairs(TOOLS) do
  register_tool(tool)
end

-- ============================================================================
-- Global keybindings
-- ============================================================================

rex.bind("shift+cmd+r", "session.refresh")

-- >>> leaf >>>
-- Managed by `leaf rex install`; `leaf rex uninstall` removes it.
-- plugin: a0bc37c27a208a88
dofile(CONFIG .. "/rex/plugins/leaf/init.lua").setup({ bin = { "leaf" } })
-- open: idle dither minimal

