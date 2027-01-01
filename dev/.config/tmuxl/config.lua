local session_name = tmuxl.session_name or ""
local ticket = session_name:match("^([A-Z]+%-%d+)$") or session_name:match("^([A-Z]+%-%d+) %(")
if ticket then
    local jira_socket = "/tmp/" .. ticket .. "-jira-stream.sock"
    local github_socket = "/tmp/" .. ticket .. "-github-stream.sock"

    tmuxl.env("WT_JIRA_SOCKET", jira_socket)
    tmuxl.env("WT_GITHUB_SOCKET", github_socket)
    tmuxl.window({
        "jira-stream watch --ticket " .. ticket .. " --socket " .. jira_socket,
        'GITHUB_TOKEN="$(gh auth token)" github-stream --socket ' .. github_socket
    })
else
    tmuxl.window(nil) -- blank shell window
end

tmuxl.window(nil)
tmuxl.window("nvim") -- open neovim
tmuxl.window(nil)
tmuxl.window(os.getenv("CODING_AGENT"))
