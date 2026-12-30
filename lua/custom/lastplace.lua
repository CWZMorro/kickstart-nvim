-- Automatically restore cursor to last known position when reopening a file
-- See `:help last-position-jump`

vim.api.nvim_create_autocmd('BufReadPost', {
  group = vim.api.nvim_create_augroup('restore-cursor-position', { clear = true }),
  callback = function(event)
    local exclude = { gitcommit = true, gitrebase = true }
    if exclude[vim.bo[event.buf].filetype] then return end

    local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
    local line_count = vim.api.nvim_buf_line_count(event.buf)
    if mark[1] > 0 and mark[1] <= line_count then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
      pcall(vim.cmd, 'normal! zvzz')
    end
  end,
})
