local capabilities = vim.tbl_deep_extend(
  "force",
  vim.lsp.protocol.make_client_capabilities(),
  require("cmp_nvim_lsp").default_capabilities()
)

-- Keymaps automáticos al adjuntar un cliente LSP
vim.api.nvim_create_autocmd("LspAttach", {
  desc = "LSP actions",
  callback = function(event)
    local opts = { buffer = event.buf }
    local map = vim.keymap.set
    map("n", "K", vim.lsp.buf.hover, opts)
    map("n", "gd", vim.lsp.buf.definition, opts)
    map("n", "gD", vim.lsp.buf.declaration, opts)
    map("n", "gi", vim.lsp.buf.implementation, opts)
    map("n", "go", vim.lsp.buf.type_definition, opts)
    map("n", "gr", vim.lsp.buf.references, opts)
    map("n", "gs", vim.lsp.buf.signature_help, opts)
    map("n", "<F2>", vim.lsp.buf.rename, opts)
    map({ "n", "x" }, "<F3>", function() vim.lsp.buf.format({ async = true }) end, opts)
    map("n", "<F4>", vim.lsp.buf.code_action, opts)
    map("n", "<leader>vd", vim.diagnostic.open_float, opts)
  end,
})

-- ===========================================
-- 1. clangd LSP configuration (Modern API)
-- ===========================================
vim.lsp.config("clangd", {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--header-insertion=iwyu",
    "--query-driver=/nix/store/*/bin/gcc",
  },
  filetypes = { "c", "cpp", "objc", "objcpp" },
  root_dir = function(filepath)
    return vim.fs.root(filepath, { "compile_commands.json", "compile_flags.txt", ".git" })
  end,
  capabilities = capabilities,
  init_options = {
    clangdFileStatus = true,
    fallbackFlags = {
      "-std=c++17",
      "-I/nix/store/62qjb50708fdhb4f2y7zxyqr1afir4fk-gcc-13.3.0/include/c++/13.3.0",
      "-I/nix/store/62qjb50708fdhb4f2y7zxyqr1afir4fk-gcc-13.3.0/include/c++/13.3.0/x86_64-unknown-linux-gnu",
      "-I/nix/store/62qjb50708fdhb4f2y7zxyqr1afir4fk-gcc-13.3.0/lib/gcc/x86_64-unknown-linux-gnu/13.3.0/include",
      "-I/nix/store/62qjb50708fdhb4f2y7zxyqr1afir4fk-gcc-13.3.0/include",
      "-I/nix/store/62qjb50708fdhb4f2y7zxyqr1afir4fk-gcc-13.3.0/lib/gcc/x86_64-unknown-linux-gnu/13.3.0/include-fixed",
      "-I/nix/store/lcxvgkg659vbvdq86mhxa599wn48f35c-glibc-2.40-36-dev/include",
    },
  },
})
vim.lsp.enable("clangd")

-- ===========================================
-- 2. Configurar C# (Roslyn)
-- ===========================================
vim.lsp.config("roslyn", {
  capabilities = capabilities,
  settings = {
    ["csharp|vb"] = {
      formatting = { enable = true },
    },
  },
})
vim.lsp.enable("roslyn")

-- ===========================================
-- 3. Configurar Java (jdtls)
-- ===========================================
vim.lsp.config("jdtls", {
  cmd = { "jdtls" },
  capabilities = capabilities,
  root_dir = function(filepath)
    return vim.fs.root(filepath, { ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" })
  end,
})
vim.lsp.enable("jdtls")

-- ===========================================
-- 4. Configurar Python (pyright)
-- ===========================================
vim.lsp.config("pyright", {
  capabilities = capabilities,
})
vim.lsp.enable("pyright")

-- ===========================================
-- 5. Configurar Rust (rust-analyzer)
-- ===========================================
vim.lsp.config("rust_analyzer", {
  capabilities = capabilities,
})
vim.lsp.enable("rust_analyzer")

-- ===========================================
-- 6. Configurar Lua (lua_ls)
-- ===========================================
vim.lsp.config("lua_ls", {
  capabilities = capabilities,
})
vim.lsp.enable("lua_ls")

-- ===========================================
-- 7. Configurar HTML (vscode-html-language-server)
-- ===========================================
vim.lsp.config("html", {
  capabilities = capabilities,
})
vim.lsp.enable("html")

-- ===========================================
-- 8. Configurar CSS (cssls)
-- ===========================================
vim.lsp.config("cssls", {
  capabilities = capabilities,
})
vim.lsp.enable("cssls")

-- ===========================================
-- 9. Configurar JSON (jsonls)
-- ===========================================
vim.lsp.config("jsonls", {
  capabilities = capabilities,
})
vim.lsp.enable("jsonls")

-- ===========================================
-- 10. Configurar YAML (yamlls)
-- ===========================================
vim.lsp.config("yamlls", {
  capabilities = capabilities,
})
vim.lsp.enable("yamlls")

-- ===========================================
-- 11. Configurar TypeScript/JavaScript (ts_ls)
-- ===========================================
vim.lsp.config("ts_ls", {
  capabilities = capabilities,
})
vim.lsp.enable("ts_ls")

-- ===========================================
-- 12. Configurar Bash (bashls)
-- ===========================================
vim.lsp.config("bashls", {
  capabilities = capabilities,
})
vim.lsp.enable("bashls")
