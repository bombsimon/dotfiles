-- `vim.lsp.buf.code_action` is always asynchronous, so fixes would land after the
-- buffer was formatted and written.
local function apply_fix_all(bufnr)
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr, method = "textDocument/codeAction" })) do
    local params = {
      textDocument = vim.lsp.util.make_text_document_params(bufnr),
      range = {
        start = { line = 0, character = 0 },
        ["end"] = { line = vim.api.nvim_buf_line_count(bufnr), character = 0 },
      },
      context = { diagnostics = {}, only = { "source.fixAll" } },
    }
    local response = client:request_sync("textDocument/codeAction", params, 1000, bufnr)

    for _, action in ipairs(response and response.result or {}) do
      -- Not every server honours `only`
      if vim.startswith(action.kind or "", "source.fixAll") then
        if not action.edit and client:supports_method("codeAction/resolve", bufnr) then
          local resolved = client:request_sync("codeAction/resolve", action, 1000, bufnr)
          action = resolved and resolved.result or action
        end

        if action.edit then
          vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
        end
      end
    end
  end
end

local function setup_autocmds(client, bufnr)
  local au_group = vim.api.nvim_create_augroup("lsp_stuff" .. bufnr, { clear = true })

  vim.api.nvim_create_autocmd("BufWritePre", {
    callback = function(args)
      -- Specific for Rust and Monkey C we want to run the code actions too
      -- because features like sorting imports are part of the LSP code action
      -- and not formatter.
      apply_fix_all(args.buf)
      vim.lsp.buf.format({}, 5000)
    end,
    buffer = bufnr,
    group = au_group,
    desc = "Formatting",
  })

  vim.api.nvim_create_autocmd({ "CursorHold" }, {
    callback = function()
      local notify = vim.notify
      vim.notify = function(_, _) end

      vim.lsp.buf.clear_references()
      vim.lsp.buf.document_highlight()

      vim.notify = notify
    end,
    buffer = bufnr,
    group = au_group,
    desc = "LSP cursor",
  })

  vim.api.nvim_create_autocmd({ "CursorHoldI" }, {
    callback = function()
      local notify = vim.notify
      vim.notify = function(_, _) end

      vim.lsp.buf.clear_references()

      vim.notify = notify
    end,
    group = au_group,
    buffer = bufnr,
    desc = "LSP cursor",
  })
end

local function custom_hover()
  if #vim.lsp.get_clients({ bufnr = 0, name = "monkeyc-lsp" }) > 0 then
    return require("garmin-monkeyc").hover()
  end

  vim.lsp.buf.hover()
end

local function setup_keybinds(_, bufnr)
  local opts = { noremap = true, buffer = bufnr }

  vim.keymap.set("n", "<C-e>", vim.diagnostic.open_float, opts)
  vim.keymap.set("n", "[e", vim.diagnostic.goto_prev, opts)
  vim.keymap.set("n", "]e", vim.diagnostic.goto_next, opts)

  vim.keymap.set("i", "<C-q>", function()
    if #vim.lsp.get_clients({ bufnr = 0, name = "monkeyc-lsp" }) > 0 then
      return require("garmin-monkeyc").signature_help()
    end

    vim.lsp.buf.signature_help({ border = "rounded" })
  end, opts)
  vim.keymap.set("n", "<C-q>", custom_hover, opts)
end

function on_attach(client, bufnr)
  setup_autocmds(client, bufnr)
  setup_keybinds(client, bufnr)
  vim.lsp.codelens.enable(true, { bufnr = bufnr })
end
