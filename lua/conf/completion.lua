-- Setup nvim-cmp
local cmp = require('cmp')

cmp.setup({
    snippet = {
        expand = function(args)
            require('luasnip').lsp_expand(args.body) -- For luasnip users
        end,
    },
    mapping = {
        ['<C-n>'] = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Select }),
        ['<C-p>'] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Select }),
        ['<C-Space>'] = cmp.mapping.complete(),
        ['<C-e>'] = cmp.mapping.close(),
        ['<CR>'] = cmp.mapping.confirm({ select = true }),
        ['<Tab>'] = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Select }),
        ['<S-Tab>'] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Select }),
    },
    sources = {
        { name = 'nvim_lsp' },
        { name = 'buffer' },
        { name = 'path' },
        { name = 'luasnip' },
        { name = 'nvim_lua' },
        { name = 'nvim_lsp_signature_help' },
    },
    formatting = {
        format = function(entry, vim_item)
            vim_item.kind = string.format('%s %s', vim_item.kind, entry.source.name)
            return vim_item
        end,
    },
})

vim.api.nvim_create_autocmd("User", {
	pattern = "TSUpdate",
	callback = function()
		require("nvim-treesitter.parsers").yi = {
			install_info = {
				path = "~/proj/vimyi",
				files = { "src/parser.c" },
			},
		}
	end,
})

vim.filetype.add({
	extension = { yi = "vimyi" },
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "vimyi",
	callback = function()
		pcall(vim.treesitter.start)
	end,
})

print()
