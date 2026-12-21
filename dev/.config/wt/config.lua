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

local function shell_quote(value)
    return "'" .. value:gsub("'", "'\\''") .. "'"
end

local target_dir = wt.worktree
local worktree_name = target_dir:match("([^/]+)/*$")
local session_name = string.format("%s (%s)", worktree_name, wt.source)
local ticket = worktree_name:match("^[A-Z]+%-%d+$")
if ticket then
    local title = jira_ticket_title(ticket)
    if title ~= "" then
        session_name = session_name .. " - " .. title
    end
end

wt.command(string.format("tmuxl -d %s --session-name=%s", shell_quote(target_dir), shell_quote(session_name)))
