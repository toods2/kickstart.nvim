-- send-to-repl
-- https://github.com/toreerdmann/send-to-repl.nvim

vim.pack.add { 'https://github.com/toreerdmann/send-to-repl.nvim' }

require('send-to-repl').setup {
    bracketed_paste = false,
    layout = {
        split = 'vertical',
        size = 0.4,
    },
}

local repl = require 'send-to-repl'

-- Move any visible, unfocused REPL window to the newest output
local function scroll_repl()
    for _, win in ipairs(vim.api.nvim_list_wins()) do
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.b[buf].send_to_repl and win ~= vim.api.nvim_get_current_win() then
            vim.api.nvim_win_set_cursor(win, { vim.api.nvim_buf_line_count(buf), 0 })
        end
    end
end

-- Wrap the plugin's send functions so each one scrolls after sending
for _, name in ipairs { 'send_line', 'send_word', 'send_cell', 'send_paragraph', 'send_visual', 'send_file', 'send_operator' } do
    local send = repl[name]
    repl[name] = function(...)
        send(...)
        scroll_repl()
    end
end

local map = vim.keymap.set

map('n', '<leader>l', repl.send_line, { desc = 'Send line to REPL' })
map('n', '<leader>p', repl.send_word, { desc = 'Send word to REPL' })
map('n', '<leader>c', repl.send_cell, { desc = 'Send cell to REPL' })
map('n', '<leader><CR>', repl.send_paragraph, { desc = 'Send paragraph to REPL' })
map('v', '<leader><CR>', repl.send_visual, { desc = 'Send selection to REPL' })
map('n', '<leader>rf', repl.send_file, { desc = 'Send file to REPL' })
map('n', '<leader>rt', repl.toggle_repl, { desc = 'Toggle REPL window' })
map(
    't', '<leader>rt',
    function()
        local esc = vim.api.nvim_replace_termcodes('<C-\\><C-n>', true, false, true)
        vim.api.nvim_feedkeys(esc, 'n', false)
        vim.schedule(repl.toggle_repl)
    end,
    { desc = 'Toggle from REPL window' }
)
map('n', '<leader>rr', repl.restart_repl, { desc = 'Restart REPL' })
map('n', 'gxc', repl.send_operator, { desc = 'Send motion to REPL' })
