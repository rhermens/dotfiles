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
        [[timeout 5s jira-stream fetch --ticket %s 2>/dev/null | jq -er --arg key %s 'select(.key == $key) | .fields | (if .issuetype.subtask then .parent.fields.summary else null end) // .summary // empty']],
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
    local jira_socket = "/tmp/" .. ticket .. "-jira-stream.sock"
    local github_socket = "/tmp/" .. ticket .. "-github-stream.sock"
    wt.tmux.env("WT_JIRA_SOCKET", jira_socket)
    wt.tmux.env("WT_GITHUB_SOCKET", github_socket)
    wt.tmux.window({
        "jira-stream watch --ticket " .. ticket .. " --socket " .. jira_socket,
        "github-stream --socket " .. github_socket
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
end

local arg = wt.args[0]
wt.tmux.window(arg and ("claude '" .. arg:gsub("'", "'\\''") .. "'") or "claude")
