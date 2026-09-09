local capabilities = vim.tbl_deep_extend(
  "force",
  vim.lsp.protocol.make_client_capabilities(),
  require("cmp_nvim_lsp").default_capabilities()
)

-- Keymaps automáticos al adjuntar un cliente LSP. Son buffer-local (solo
-- existen en buffers con LSP activo) — which-key los detecta solo por su
-- `desc`, no hace falta declararlos en which-key.lua (eso es solo para
-- atajos <leader> globales/estáticos, ver el grupo "Lenguaje / LSP" ahí).
vim.api.nvim_create_autocmd("LspAttach", {
  desc = "LSP actions",
  callback = function(event)
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = event.buf, desc = desc })
    end
    map("n", "K", vim.lsp.buf.hover, "LSP: hover (documentación)")
    map("n", "gd", vim.lsp.buf.definition, "LSP: ir a definición")
    map("n", "gD", vim.lsp.buf.declaration, "LSP: ir a declaración")
    map("n", "gi", vim.lsp.buf.implementation, "LSP: ir a implementación")
    map("n", "go", vim.lsp.buf.type_definition, "LSP: ir a definición de tipo")
    map("n", "gr", vim.lsp.buf.references, "LSP: ver referencias")
    map("n", "gs", vim.lsp.buf.signature_help, "LSP: ver firma de función")
    map("n", "<F2>", vim.lsp.buf.rename, "LSP: renombrar símbolo")
    map({ "n", "x" }, "<F3>", function() vim.lsp.buf.format({ async = true }) end, "LSP: formatear código")
    map("n", "<F4>", vim.lsp.buf.code_action, "LSP: acciones de código")
    map("n", "<leader>le", vim.diagnostic.open_float, "LSP: diagnóstico en línea actual")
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
  filetypes = { "c", "cpp", "objc", "objcpp", "arduino" },
  -- root_dir debe ser async (bufnr, on_dir) en la API nueva de vim.lsp.enable;
  -- la firma vieja sync(filepath) hace que el auto-attach se cuelgue en
  -- silencio esperando un on_dir() que nunca se llama.
  root_dir = function(bufnr, on_dir)
    on_dir(vim.fs.root(bufnr, { "compile_commands.json", "compile_flags.txt", ".git" }))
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
-- El default de roslyn.nvim (lsp/roslyn.lua) solo manda --stdio. Eso
-- alcanza cuando el binario viene con un wrapper (ej. el paquete
-- "roslyn" de Mason), pero apuntando directo al binario real de Nix
-- (roslyn-ls) hace falta pasarle --logLevel y --extensionLogDirectory
-- a mano: Microsoft.CodeAnalysis.LanguageServer los pide como
-- obligatorios y muere al toque si faltan ("Option '--logLevel' is
-- required"). Se reusa el path resolver real del plugin
-- (roslyn.utils.get_roslyn_lsp_path) en vez de hardcodear el binario.
vim.lsp.config("roslyn", {
  cmd = {
    require("roslyn.utils").get_roslyn_lsp_path(),
    "--logLevel=Information",
    "--extensionLogDirectory=" .. vim.fs.dirname(vim.lsp.log.get_filename()),
    "--stdio",
  },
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
  -- Mismo fix que clangd: root_dir debe ser async (bufnr, on_dir).
  root_dir = function(bufnr, on_dir)
    on_dir(vim.fs.root(bufnr, { ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" }))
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
