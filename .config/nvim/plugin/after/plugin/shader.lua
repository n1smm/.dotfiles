vim.filetype.add({
  extension = {
    glsl = 'glsl',
    vert = 'glsl',
    frag = 'glsl',
    geom = 'glsl',
    tesc = 'glsl',
    tese = 'glsl',
    comp = 'glsl',
  },

	-- some engines use .vs/.fs. .fs is F# by default in Neovim,
  pattern = {
    ['.*%.fs'] = function(_, bufnr)
      local head = table.concat(vim.api.nvim_buf_get_lines(bufnr, 0, 40, false), '\n')
      if head:match('#version') or head:match('gl_Frag') or head:match('void%s+main') then
        return 'glsl'
      end
      return nil
    end,
  },
})

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'glsl',
  callback = function()
    vim.bo.commentstring = '// %s'
    -- lets `gf` jump into `#include "common.glsl"`
    vim.bo.suffixesadd = '.glsl,.vert,.frag'
  end,
})
