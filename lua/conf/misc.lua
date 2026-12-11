vim.opt.expandtab = false
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"

vim.g.netrw_banner = 0

local opts = { noremap = true, silent = true }

vim.api.nvim_set_keymap('n', '<M-h>', '<C-w>h', opts)
vim.api.nvim_set_keymap('n', '<M-j>', '<C-w>j', opts)
vim.api.nvim_set_keymap('n', '<M-k>', '<C-w>k', opts)
vim.api.nvim_set_keymap('n', '<M-l>', '<C-w>l', opts)

vim.api.nvim_set_keymap('n', '<leader>pc', ':set clipboard=unnamedplus<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader>l', ':Lspsaga diagnostic_jump_prev<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader>uc', ':set clipboard=unnamed<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader>n', ':Cargo build<CR>', { noremap = true, silent = false })

function vsplit_telescope(vsplit)
	require("telescope.builtin").find_files({
		attach_mappings = function(prompt_bufnr, map)
			local action_state = require("telescope.actions.state")
			local actions = require("telescope.actions")

			actions.select_default:replace(function()
				local entry = action_state.get_selected_entry()

				actions.close(prompt_bufnr)

				if vsplit then
					vim.cmd("vsplit " .. vim.fn.fnameescape(entry.path))
				else
					vim.cmd("split " .. vim.fn.fnameescape(entry.path))
				end
			end)

			return true
		end,
	})
end

vim.api.nvim_set_keymap('n', '<leader>fv', ':lua vsplit_telescope(true)<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader>fh', ':lua vsplit_telescope(false)<CR>', { noremap = true, silent = true })

vim.keymap.set('n', '<leader>,', function()
	vim.cmd("Lspsaga term_toggle")

	vim.defer_fn(function()
		if vim.fn.filereadable('./gradlew') == 1 then
			vim.api.nvim_feedkeys('./gradlew build && exit\n', 'n', false)
		elseif vim.fn.filereadable('./scripts/build.sh') == 1 then
			vim.api.nvim_feedkeys('./scripts/build.sh && exit\n', 'n', false)
		else
			vim.api.nvim_feedkeys('mkdir -p bin && cd bin && cmake .. && make && [ $? -eq 0 ] && exit\n', 'n', false)
		end
	end, 100)
end, { noremap = true, silent = true })

vim.keymap.set('n', '<leader>.', function()
  vim.cmd('Lspsaga term_toggle')
  vim.defer_fn(function()
    vim.api.nvim_feedkeys('./$(fd --exclude bin/CMakeFiles -t x . . | sort | head -n 1) && exit || echo "Process failed with exit code $?"\n', 'n', false)
  end, 100)
end, { noremap = true, silent = true })

vim.api.nvim_set_keymap('n', '<leader>e', ':close<CR>', { noremap = true, silent = false })
vim.api.nvim_set_keymap('n', '<leader>m', 'o// NOTE FOR SELF: make it an i64 instead of an i53 (check tg docs for more info)<Esc>', { noremap = true, silent = false })
function cycle_letter()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local current_line = vim.fn.getline(row)
  col = col + 1
  local current_char = current_line:sub(col, col)

  if current_char:match("[%a]") then
    local next_char
    if current_char:match("[%l]") then
      next_char = string.char(((string.byte(current_char) - string.byte('a') + 1) % 26) + string.byte('a'))
    elseif current_char:match("[%u]") then
      next_char = string.char(((string.byte(current_char) - string.byte('A') + 1) % 26) + string.byte('A'))
    end

    local new_line = current_line:sub(1, col - 1) .. next_char .. current_line:sub(col + 1)
    vim.fn.setline(row, new_line)
  end
end

-- Key mapping to cycle letters (e.g., using `Ctrl-L`)
vim.api.nvim_set_keymap('n', '<C-w>', ':lua cycle_letter()<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<A-CR>', ':Lspsaga code_action<CR>', { noremap = true })
vim.cmd("colorscheme catppuccin")
vim.opt.guicursor = "i:block"
vim.opt.undodir = vim.fn.expand("~/.config/nvim/undo/")
vim.opt.undofile = true

vim.api.nvim_create_autocmd({"BufRead", "BufNewFile"}, {
    pattern = "*",
    callback = function()
        vim.opt_local.expandtab = false
        vim.opt_local.tabstop = 4
        vim.opt_local.shiftwidth = 4
        vim.opt_local.softtabstop = 4
    end
})

-- Register the Haxe parser. The main branch reads this when it
-- installs/updates parsers, so register it in a `TSUpdate` autocommand.
vim.api.nvim_create_autocmd("User", {
	pattern = "TSUpdate",
	callback = function()
		require("nvim-treesitter.parsers").haxe = {
			install_info = {
				url = "https://github.com/vantreeseba/tree-sitter-haxe",
				branch = "main",
				-- pull the highlights/locals/injections/folds queries from the repo
				queries = "queries",
			},
		}
	end,
})

-- Associate *.hx files with the `haxe` filetype/language.
vim.filetype.add({ extension = { hx = "haxe" } })

-- Enable tree-sitter highlighting for Haxe buffers.
vim.api.nvim_create_autocmd("FileType", {
	pattern = "haxe",
	callback = function()
		vim.treesitter.start()
	end,
})
