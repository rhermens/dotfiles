local leader = "ctrl+b"

rex.bind(leader .. ">c", "client.tab.new")
rex.bind(leader .. ">s", "session.switch")
rex.bind(leader .. ">f", "pick_project_session")

for digit = 1, 9 do
  rex.bind(leader .. ">" .. digit, "client.tab.goto", { index = digit })
end

rex.action{
  name = "pick_project_session",
  title = "Pick Project Session",
  run = function(ctx)
    if not ctx.client_id then error("Open the project picker from a Rex client", 0) end

    local target, target_err = rex.call("target.resolve", {
      kinds = { "window" },
      queries = { "" },
      context = { session_id = ctx.session_id, block_id = ctx.block_id },
    })
    if target_err then error(target_err, 0) end
    local window = target.results[1].target
    if not window then error("No window for the project picker", 0) end

    local config_dir = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
    local _, err = rex.session.new_layer{
      window_id = window.window_id,
      bounds = { 0.1, 0.15, 0.8, 0.7 },
      focus = true,
      layout = rex.layout.block{
        flavor = "com.superlogical.terminal.shell",
        label = "Pick Project Session",
        options = {
          command = { "bash", config_dir .. "/rex/fzf-session.sh" },
        },
      },
    }
    if err then error(err, 0) end
  end,
}

rex.action{
  name = "cycle_session_tab",
  title = "Cycle Tabs in Current Session",
  args = { backward = "boolean?" },
  run = function(ctx, args)
    local view, err = rex.call("session.view", { session_id = ctx.session_id })
    if err then error(err, 0) end

    local tabs = view.windows or {}
    if #tabs < 2 then return end

    -- Start from this client's tab, even if another client changed the session's active tab.
    local current, active
    for index, tab in ipairs(tabs) do
      if ctx.block_id and tab.focused_block_id == ctx.block_id then
        current = index
        break
      end
      if tab.window_id == view.active_window_id then active = index end
    end
    current = current or active
    if not current then return end

    local step = args.backward and -1 or 1
    rex.client.queue("client.tab.goto", { index = (current - 1 + step) % #tabs + 1 })
  end,
}

rex.bind("ctrl+tab", "cycle_session_tab")
rex.bind("ctrl+shift+tab", "cycle_session_tab", { backward = true })
