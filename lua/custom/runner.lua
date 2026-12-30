-- Universal file/project runner + toggleable bottom terminal
-- <leader>tt : Toggle persistent bottom terminal
-- <leader>rr : Run current file (auto-detects language)
-- <leader>rb : Build project (Gradle, Maven, Cargo, npm/pnpm, Make, Nix)

local term_buf = nil
local term_win = nil
local term_job = nil

local function ensure_term(enter_insert)
  if term_win and vim.api.nvim_win_is_valid(term_win) then
    vim.api.nvim_set_current_win(term_win)
    if enter_insert then vim.cmd 'startinsert' end
    return
  end

  local valid_buf = term_buf and vim.api.nvim_buf_is_valid(term_buf) and term_job and vim.fn.jobwait({ term_job }, 0)[1] == -1
  vim.cmd 'botright 15split'
  term_win = vim.api.nvim_get_current_win()

  if valid_buf then
    vim.api.nvim_win_set_buf(term_win, term_buf)
  else
    term_buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_win_set_buf(term_win, term_buf)
    term_job = vim.fn.jobstart({ vim.o.shell }, {
      term = true,
      on_exit = function()
        term_job = nil
      end,
    })
  end

  if enter_insert then vim.cmd 'startinsert' end
end

local function toggle_term()
  if term_win and vim.api.nvim_win_is_valid(term_win) then
    vim.api.nvim_win_close(term_win, true)
    term_win = nil
  else
    ensure_term(true)
  end
end

local function run_in_term(cmd)
  local prev_win = vim.api.nvim_get_current_win()
  ensure_term(false)
  vim.fn.chansend(term_job, cmd .. '\n')
  vim.cmd 'normal! G'
  if vim.api.nvim_win_is_valid(prev_win) then vim.api.nvim_set_current_win(prev_win) end
end

local function run_current_file()
  vim.cmd 'silent! write'
  local ft = vim.bo.filetype
  local file = vim.fn.shellescape(vim.fn.expand '%:p')
  local out = vim.fn.shellescape('/tmp/' .. vim.fn.expand '%:t:r')

  local runners = {
    python = 'python3 ' .. file,
    java = 'java ' .. file,
    javascript = (vim.fn.executable 'bun' == 1 and 'bun ' or 'node ') .. file,
    typescript = (vim.fn.executable 'bun' == 1 and 'bun ' or 'node ') .. file,
    sh = 'bash ' .. file,
    bash = 'bash ' .. file,
    fish = 'fish ' .. file,
    lua = 'nvim -l ' .. file,
    c = 'gcc ' .. file .. ' -o ' .. out .. ' && ' .. out,
    cpp = 'g++ ' .. file .. ' -o ' .. out .. ' && ' .. out,
    rust = vim.fs.root(0, { 'Cargo.toml' }) and 'cargo run' or ('rustc ' .. file .. ' -o ' .. out .. ' && ' .. out),
  }

  local cmd = runners[ft]
  if not cmd then
    vim.notify('No runner configured for filetype: ' .. ft, vim.log.levels.WARN)
    return
  end

  run_in_term(cmd)
end

local function build_project()
  vim.cmd 'silent! wall'

  local checks = {
    { marker = 'gradlew', cmd = './gradlew build' },
    { marker = 'pom.xml', cmd = 'mvn compile' },
    { marker = 'Cargo.toml', cmd = 'cargo build' },
    { marker = 'Makefile', cmd = 'make' },
    { marker = 'package.json', cmd = vim.fn.executable 'pnpm' == 1 and 'pnpm run build' or 'npm run build' },
    { marker = 'flake.nix', cmd = 'nix build' },
  }

  for _, item in ipairs(checks) do
    local root = vim.fs.root(0, { item.marker })
    if root then
      run_in_term('cd ' .. vim.fn.shellescape(root) .. ' && ' .. item.cmd)
      return
    end
  end

  vim.notify('No build system detected (gradlew, pom.xml, Cargo.toml, Makefile, package.json, flake.nix)', vim.log.levels.WARN)
end

vim.keymap.set('n', '<leader>tt', toggle_term, { desc = '[T]oggle [T]erminal' })
vim.keymap.set('n', '<leader>rr', run_current_file, { desc = '[R]un current file' })
vim.keymap.set('n', '<leader>rb', build_project, { desc = '[R]un project [B]uild' })
