require("mason").setup()

-- Mason-LSPConfig setup
require("mason-lspconfig").setup({
    ensure_installed = { "clangd", "omnisharp_mono" },
    automatic_installation = true,
})

vim.lsp.config.rust_analyzer = {
    on_attach = on_attach,
    flags = flags,

    settings = {
        ["rust-analyzer"] = {
            cargo = {
                allFeatures = true,
                loadOutDirsFromCheck = true,
            },
            checkOnSave = true,

            procMacro = {
                enable = true,
            },
        },
    },
}

vim.lsp.config.jdtls = {
	init_options = {
		settings = {
			java = {
				imports = {
					gradle = {
						wrapper = {
							checksums = {
								{
									sha256 = '621008afc4f5d59357fcf06ffa644dd5aade5e091bdc363742710445f73cdaf8',
									allowed = true
								}
							},
						}
					}
				},
			},
		}
	}
	-- java = {
		-- imports = {
			-- gradle = {
				-- wrapper = {
					-- checksums = {
						-- {sha256 = "621008afc4f5d59357fcf06ffa644dd5aade5e091bdc363742710445f73cdaf8", allowed = true}
					-- }
				-- }
			-- }
		-- }
	-- }
}

vim.lsp.enable("rust_analyzer")

-- on_attach: keymaps for LSP features
local on_attach = function(_, bufnr)
    local opts = { noremap = true, silent = true }
    local keymap = vim.api.nvim_buf_set_keymap

    keymap(bufnr, "n", "gd", "<cmd>lua vim.lsp.buf.definition()<CR>", opts)
    keymap(bufnr, "n", "gr", "<cmd>lua vim.lsp.buf.references()<CR>", opts)
    keymap(bufnr, "n", "K",  "<cmd>lua vim.lsp.buf.hover()<CR>", opts)
    keymap(bufnr, "n", "<C-k>", "<cmd>lua vim.lsp.buf.signature_help()<CR>", opts)
end

-- Common flags
local flags = {
    debounce_text_changes = 150,
}

-- OmniSharp binary path (Mason)
local omnisharp_path =
    vim.fn.stdpath("data")
    .. "/mason/packages/omnisharp-mono/omnisharp-mono"

-- 🔹 OmniSharp config (NEW API)
vim.lsp.config.omnisharp = {
    cmd = {
        omnisharp_path,
        "--languageserver",
        "--hostPID",
        tostring(vim.fn.getpid()),
        "--stdio",
    },
    filetypes = { "cs", "csharp" },
    root_dir = vim.fs.root(0, { "*.sln", "*.csproj", ".git" }),
    on_attach = on_attach,
    flags = flags,
    settings = {
        useModernNet = true,
    },
}

-- 🔹 clangd (example, minimal)
vim.lsp.config.clangd = {
    on_attach = on_attach,
    flags = flags,
}

vim.lsp.config.taplo = {
	cmd = { "taplo lsp" },  -- path to the Taplo LSP binary
	root_dir = vim.fs.dirname(vim.fs.find({ ".git" }, { upward = true })[1] or vim.loop.cwd()),
	settings = {
		toml = {
			schemas = {
				["file:///home/illia/sob_config.schema.json"] = "sob.toml",
			},
		},
	},
	on_attach = function(client, bufnr)
		local opts = { noremap=true, silent=true }
		vim.api.nvim_buf_set_keymap(bufnr, "n", "gd", "<cmd>lua vim.lsp.buf.definition()<CR>", opts)
		vim.api.nvim_buf_set_keymap(bufnr, "n", "K", "<cmd>lua vim.lsp.buf.hover()<CR>", opts)
	end,
}
