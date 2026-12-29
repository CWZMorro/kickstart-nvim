-- nvim-jdtls (Java LSP with per-project workspaces & refactorings)
-- https://github.com/mfussenegger/nvim-jdtls

vim.pack.add { 'https://github.com/mfussenegger/nvim-jdtls' }

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('nvim-jdtls-setup', { clear = true }),
  pattern = 'java',
  callback = function()
    local jdtls = require 'jdtls'

    local jdtls_bin = vim.fn.stdpath 'data' .. '/mason/bin/jdtls'
    if vim.fn.executable(jdtls_bin) ~= 1 then
      if vim.fn.executable 'jdtls' == 1 then
        jdtls_bin = 'jdtls'
      else
        vim.notify('jdtls not found yet — wait for :Mason to finish installing it, then reopen this file.', vim.log.levels.WARN)
        return
      end
    end

    local root_dir = vim.fs.root(0, { 'gradlew', 'mvnw', 'build.gradle', 'build.gradle.kts', 'pom.xml', '.git' }) or vim.fn.getcwd()
    local project_name = vim.fn.fnamemodify(root_dir, ':p:h:t')
    local workspace_dir = vim.fn.stdpath 'cache' .. '/jdtls/workspace/' .. project_name

    local ok_blink, blink = pcall(require, 'blink.cmp')
    local capabilities = ok_blink and blink.get_lsp_capabilities() or nil

    jdtls.start_or_attach {
      cmd = { jdtls_bin, '-data', workspace_dir },
      root_dir = root_dir,
      capabilities = capabilities,
      settings = {
        java = {
          signatureHelp = { enabled = true },
          sources = {
            organizeImports = {
              starThreshold = 9999,
              staticStarThreshold = 9999,
            },
          },
          codeGeneration = {
            useBlocks = true,
          },
        },
      },
      on_attach = function(_, bufnr)
        local map = function(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = 'Java: ' .. desc })
        end
        map('n', '<leader>jo', jdtls.organize_imports, '[O]rganize Imports')
        map('n', '<leader>jv', jdtls.extract_variable, 'Extract [V]ariable')
        map('v', '<leader>jv', function() jdtls.extract_variable(true) end, 'Extract [V]ariable')
        map('n', '<leader>jc', jdtls.extract_constant, 'Extract [C]onstant')
        map('v', '<leader>jc', function() jdtls.extract_constant(true) end, 'Extract [C]onstant')
        map('v', '<leader>jm', function() jdtls.extract_method(true) end, 'Extract [M]ethod')
      end,
    }
  end,
})
