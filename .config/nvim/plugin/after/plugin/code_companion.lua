require("codecompanion").setup({
	interactions = {
		chat = {
			adapter = "deepseek",
			model = "deepseek-v4-flash",
		},
	},
	display = {
		chat = {
			window = {
				layout = "vertical",
				position = "left",
				width = 1 / 3,
			},
		},
	},
	opts = {
		log_level = "DEBUG",
	},
	adapters = {
		http = {
			deepseek = function()
				return require("codecompanion.adapters").extend("deepseek",{
					env = {
						api_key = "file:~/.deepseek_key",
					},
				})
			end,
		},
	},
})

--togle chat with <leader>cd
vim.keymap.set("n", "<leader>cd", ":CodeCompanionChat toggle<CR>", {noremap = true, silent = true})

-- display = {
--     chat = {
--       window = {
--         buflisted = false, -- List the chat buffer in the buffer list?
--         sticky = false, -- Chat window follows when switching tabs (ignored when `pertab` is true)
--         pertab = false, -- Treat each tab as having its own chat window?

--         layout = "vertical", -- float|vertical|horizontal|tab|buffer
--         full_height = true, -- for vertical layout
--         position = nil, -- left|right|top|bottom (nil will default depending on vim.opt.splitright|vim.opt.splitbelow)

--         -- NOTE: You can set these to 0 for auto width/height
--         width = 0.5, ---@return number|fun(): number
--         height = 0.8, ---@return number|fun(): number

--         border = "single",
--         relative = "editor",
