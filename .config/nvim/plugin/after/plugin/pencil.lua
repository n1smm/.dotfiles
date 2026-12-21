-- vim-pencil is a pure vimscript plugin (no lua/ dir), so it is configured
-- through g: variables and its autoload functions, not require().

vim.g["pencil#wrapModeDefault"] = "soft" -- default to soft wrap
vim.g["pencil#textwidth"] = 90
vim.g["pencil#conceallevel"] = 2
vim.g["pencil#autoformat"] = 1

local group = vim.api.nvim_create_augroup("pencil", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "markdown", "mkd", "text", "tex", "latex" },
  callback = function()
    vim.fn["pencil#init"]()
  end,
})

-- toggles
vim.keymap.set("n", "<leader>ps", "<cmd>PencilSoft<cr>", { desc = "Pencil: soft wrap" })
vim.keymap.set("n", "<leader>ph", "<cmd>PencilHard<cr>", { desc = "Pencil: hard wrap" })
vim.keymap.set("n", "<leader>po", "<cmd>PencilToggle<cr>", { desc = "Pencil: toggle" })
