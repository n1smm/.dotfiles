-- local vimtex = require('vimtex_config')

vim.cmd('filetype plugin indent on')
vim.cmd('syntax enable')

vim.g.vimtex_compiler_method = 'latexmk'
vim.g.vimtex_view_method = 'zathura'
vim.g.vimtex_quickfix_mode=0
vim.g.tex_flavor = 'latex'
vim.opt.conceallevel = 1
vim.g.tex_conceal = 'abdmg'


-- Mappings list:
-- - `<localleader>li` — `:VimtexInfo`
-- - `<localleader>lt` — `:VimtexTocToggle`
-- - `<localleader>le` — `:VimtexErrors`
-- - `<localleader>lv` — `:VimtexView`
-- - `<localleader>ll` — `:VimtexCompile`
-- - `<localleader>lk` — `:VimtexStop`?
-- - `<localleader>lc` — `:VimtexClean`?
-- - `<localleader>lC` — `:VimtexClean!`?
-- - `<localleader>lq` — `:VimtexStatus`? 
-- - `<localleader>lqa` — `:VimtexStatus`?
-- - `<localleader>ls` — `:VimtexToggleMain`?
-- - `<localleader>lI` — imaps?
-- - `<localleader>lp` — ? 
-- - `<localleader>lT` — ?
