-- Open lazygit in a floating terminal window (<leader>lg or :LazyGit)

local function open_lazygit()
  if vim.fn.executable 'lazygit' ~= 1 then
    vim.notify('lazygit is not installed or not in PATH', vim.log.levels.ERROR)
    return
  end

  local buf = vim.api.nvim_create_buf(false, true)
  local width = math.floor(vim.o.columns * 0.9)
  local height = math.floor(vim.o.lines * 0.9)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    style = 'minimal',
    border = 'rounded',
  })

  vim.fn.jobstart({ 'lazygit' }, {
    term = true,
    on_exit = function()
      vim.schedule(function()
        if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
        if vim.api.nvim_buf_is_valid(buf) then vim.api.nvim_buf_delete(buf, { force = true }) end
        vim.cmd 'checktime'
      end)
    end,
  })

  vim.cmd 'startinsert'
end

vim.api.nvim_create_user_command('LazyGit', open_lazygit, { desc = 'Open LazyGit' })
vim.keymap.set('n', '<leader>lg', open_lazygit, { desc = 'Open [L]azy[G]it' })
