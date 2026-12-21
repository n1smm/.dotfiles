--vim-rest-console config/automatic start

vim.api.nvim_create_user_command('Rest', function()
	local rest_file = vim.fn.expand('~/.config/nvim/rest_calls.rest')
	vim.cmd('edit ' .. rest_file)
	vim.cmd('setfiletype rest')
end, {})

vim.api.nvim_create_user_command('RestSend', function()
	vim.cmd('stopinsert')
	vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<C-j>', true, false, true), 'm', false)
end, {})
