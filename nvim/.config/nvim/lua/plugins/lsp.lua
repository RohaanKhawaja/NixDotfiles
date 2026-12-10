-- Diagnostic signs
vim.diagnostic.config({
  virtual_text = true,           -- show errors inline
  signs = true,                  -- show signs in gutter
  underline = true,              -- underline problematic code
  update_in_insert = false,      -- don't update diagnostics in insert mode
  severity_sort = true,          -- sort by severity
  float = {
    border = "rounded",
    source = true,               -- show which LSP reported the error
  },
})

-- Keybinds (only active when LSP attaches to buffer)
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local opts = { buffer = event.buf, noremap = true }

    vim.keymap.set('n', 'gd',         vim.lsp.buf.definition,      vim.tbl_extend("force", opts, { desc = "Go to definition" }))
    vim.keymap.set('n', 'gD',         vim.lsp.buf.declaration,     vim.tbl_extend("force", opts, { desc = "Go to declaration" }))
    vim.keymap.set('n', 'gi',         vim.lsp.buf.implementation,  vim.tbl_extend("force", opts, { desc = "Go to implementation" }))
    vim.keymap.set('n', 'gr',         vim.lsp.buf.references,      vim.tbl_extend("force", opts, { desc = "Go to references" }))
    vim.keymap.set('n', 'K',          vim.lsp.buf.hover,           vim.tbl_extend("force", opts, { desc = "Hover documentation" }))
    vim.keymap.set('n', '<Leader>rn', vim.lsp.buf.rename,          vim.tbl_extend("force", opts, { desc = "Rename symbol" }))
    vim.keymap.set('n', '<Leader>ca', vim.lsp.buf.code_action,     vim.tbl_extend("force", opts, { desc = "Code action" }))
    vim.keymap.set('n', '<Leader>lf', vim.lsp.buf.format,          vim.tbl_extend("force", opts, { desc = "Format buffer" }))
    vim.keymap.set('n', '[d', function() vim.diagnostic.jump({ count = -1 }) end, vim.tbl_extend("force", opts, { desc = "Previous diagnostic" }))
    vim.keymap.set('n', ']d', function() vim.diagnostic.jump({ count =  1 }) end, vim.tbl_extend("force", opts, { desc = "Next diagnostic" }))

   -- Copy diagnostic message under cursor
    vim.keymap.set('n', '<Leader>cy', function()
      local diag = vim.diagnostic.get(0, { lnum = vim.fn.line('.') - 1 })
      if #diag > 0 then
        vim.fn.setreg('+', diag[1].message)
        vim.notify("Copied: " .. diag[1].message)
      end
    end, vim.tbl_extend("force", opts, { desc = "Copy diagnostic message" }))
  end,
})

-- LSP servers
local servers = {
  "clangd",          -- C/C++
  "pyright",         -- Python
  "texlab",          -- LaTeX
  "zls",             -- Zig
  "jdtls",           -- Java
  "marksman",        -- Markdown
  "bashls",          -- Bash
  "nixd",            -- Nix
  "jsonls",          -- JSON
  "yamlls",          -- YAML
  "taplo",           -- TOML
  "cmake",           -- CMake
}

for _, server in ipairs(servers) do
  vim.lsp.config(server, {})
  vim.lsp.enable(server)
end

-- Lua LSP (configured separately since it needs specific settings)
vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim", "hl" }
      },
      workspace = {
        library = vim.api.nvim_get_runtime_file("", true),
        checkThirdParty = false,
      },
    },
  },
})
vim.lsp.enable('lua_ls')

-- Typst LSP (exports the PDF on save so tdf can reload it)
vim.lsp.config('tinymist', {
  settings = {
    exportPdf = "onSave",
  },
})
vim.lsp.enable('tinymist')

-- Diagnostics and LSP toggles
vim.keymap.set("n", "<Leader>lt", function()
  local on = not vim.diagnostic.is_enabled()
  vim.diagnostic.enable(on)
  vim.notify("Diagnostics (global): " .. (on and "on" or "off"))
end, { desc = "Toggle diagnostics (global)" })

vim.keymap.set("n", "<Leader>lb", function()
  local buf = vim.api.nvim_get_current_buf()
  local on = not vim.diagnostic.is_enabled({ bufnr = buf })
  vim.diagnostic.enable(on, { bufnr = buf })
  vim.notify("Diagnostics (buffer): " .. (on and "on" or "off"))
end, { desc = "Toggle diagnostics (buffer)" })

vim.keymap.set("n", "<Leader>lT", function()
  local clients = vim.lsp.get_clients({ bufnr = 0 })
  if #clients > 0 then
    for _, c in ipairs(clients) do
      c:stop()
    end
    vim.notify("LSP stopped (buffer)")
  else
    -- Servers are still enabled, so reloading re-fires FileType and they reattach
    vim.cmd("silent! write")
    vim.cmd("silent! edit")
    vim.notify("LSP started (buffer)")
  end
end, { desc = "Toggle LSP (buffer)" })
