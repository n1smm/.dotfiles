require("obsidian").setup{
  picker = {
	name = "telescope.nvim"
  },
  legacy_commands = false,
  workspaces = {
	{
	  name = "work",
	  path = "~/code_tuts_other/notes",
	},
	{
	  name = "notes",
	  path = "~/Documents/notes_things",
	},
  },
  templates = {
	folder = "templates",
	date_format = "%d-%m-%Y-%a",
	time_format = "%H:%M",
  },
}
