wt.worktrees_directory("$HOME/.worktrees")

wt.copy({ glob = "**/.env", glob_ignore = "**/node_modules/**" })
wt.copy({ glob = "**/.env.test", glob_ignore = "**/node_modules/**" })
wt.copy({ glob = "**/.env.test.local", glob_ignore = "**/node_modules/**" })

wt.command("pnpm i")

local function session_label(label)
    return label:gsub('[%c"\\$`#;]', " "):gsub("%s+", " "):match("^%s*(.-)%s*$")
end

local function jira_ticket_title(ticket)
    local command = string.format(
        [[timeout 5s jira-stream fetch --ticket %s 2>/dev/null | jq -er --arg key %s 'select(.key == $key) | .fields.summary // empty']],
        ticket, ticket
    )
    local pipe = io.popen(command, "r")
    if not pipe then
        return ""
    end
    local summary = pipe:read("*a") or ""
    return pipe:close() and session_label(summary) or ""
end

-- Create a tmux session with extra windows
wt.tmux.session(true)
local ticket = wt.worktree and wt.worktree:match("^[A-Z]+%-%d+$")
if ticket then
    wt.tmux.window({
        "jira-stream watch --ticket " .. ticket .. " --socket /tmp/" .. wt.worktree .. "-jira-stream.sock",
        "github-stream --socket /tmp/" .. wt.worktree .. "-github-stream.sock"
    })
else
    wt.tmux.window(nil) -- blank shell window
end
wt.tmux.window(nil)
wt.tmux.window("nvim") -- open neovim
wt.tmux.window(nil)

if ticket then
    local name = string.format("%s (%s)", wt.worktree, wt.source)
    local title = jira_ticket_title(ticket)
    wt.tmux.session_name(title ~= "" and (name .. " - " .. title) or name)
    local command = 'claude --append-system-prompt "$(cat "$HOME/dotfiles/ai/SOCKETS.md")"'
    wt.tmux.window(wt.args[0] and string.format('%s "%s"', command, wt.args[0]) or command)
else
    wt.tmux.window(wt.args[0] and string.format("claude \"%s\"", wt.args[0]) or "claude")
end
