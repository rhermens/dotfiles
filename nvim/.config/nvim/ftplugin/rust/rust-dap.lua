local dap = require('dap')

-- Use Apple's debugger on macOS and pkgs.lldb on Linux.
local is_macos = vim.fn.has("mac") == 1
dap.adapters.lldb = {
    type = "executable",
    command = is_macos and "/usr/bin/xcrun" or "lldb-dap",
    args = is_macos and { "lldb-dap" } or nil,
    name = "lldb",
}

dap.configurations.rust = {
    {
        type = "lldb",
        request = "launch",
        name = "Launch Rust executable",
        program = function()
            local path = vim.fn.input({
                prompt = "Path to executable: ",
                default = vim.fn.getcwd() .. "/target/debug/",
                completion = "file",
            })
            return (path and path ~= "") and path or dap.ABORT
        end,
        cwd = "${workspaceFolder}",
        stopOnEntry = false,
        args = {},
    },
    {
        type = "lldb",
        request = "attach",
        name = "Attach to Rust process",
        pid = function()
            local pid = dap.utils.pick_process()
            return pid or dap.ABORT
        end,
        cwd = "${workspaceFolder}",
    },
}
