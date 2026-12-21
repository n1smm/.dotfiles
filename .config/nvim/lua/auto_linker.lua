-- auto_linker.lua
-- On save, scans frontmatter "automatic_tags" and wraps matching bare words
-- in the body text with [[wiki links]].

local M = {}

-- Escape Lua pattern special characters.
local function escape_pattern(s)
  return s:gsub("([%.%+%-%*%?%[%]%^%$%%%(%)])", "%%%1")
end

-- Parse the "automatic_tags" list from YAML frontmatter.
-- Returns a table of { word = target } mappings, e.g.:
--   - Johnny              → { Johnny = "Johnny" }
--   - Trackoon [corp]     → { Trackoon = "corp" }
local function parse_automatic_tags(lines)
  if #lines == 0 then
    return {}
  end

  -- Only proceed if the first line is frontmatter opening.
  local first = lines[1]:match("^%s*(.-)%s*$") or ""
  if first ~= "---" then
    return {}
  end

  local in_frontmatter = false
  local yaml_lines = {}

  for _, line in ipairs(lines) do
    local t = line:match("^%s*(.-)%s*$")
    if t == "---" then
      if not in_frontmatter then
        in_frontmatter = true
      else
        break
      end
    elseif in_frontmatter then
      table.insert(yaml_lines, line)
    end
  end

  -- Walk yaml lines to find automatic_tags block.
  local map = {}
  local in_auto_tags = false

  for _, line in ipairs(yaml_lines) do
    if line:match("^%s*automatic_tags%s*:%s*$") then
      in_auto_tags = true
    elseif in_auto_tags then
      -- Try mapped form:  - word [target]
      local word, target = line:match("^%s*%-%s+(.+)%s+%[(.+)%]%s*$")
      if word then
        map[vim.trim(word)] = vim.trim(target)
      else
        -- Try simple form:  - word
        local simple = line:match("^%s*%-%s+(.+)$")
        if simple then
          simple = vim.trim(simple)
          map[simple] = simple
        else
          -- No longer a list item — exit the block.
          in_auto_tags = false
        end
      end
    end
  end

  return map
end

-- Find the 1-indexed line number where body text starts (after frontmatter).
local function body_start_line(lines)
  if #lines == 0 then
    return 1
  end
  if (lines[1]:match("^%s*(.-)%s*$") or "") ~= "---" then
    return 1
  end
  for i = 2, #lines do
    if (lines[i]:match("^%s*(.-)%s*$") or "") == "---" then
      return i + 1
    end
  end
  return #lines + 1
end

-- Check whether column `col` inside `line` sits within a [[…]] span.
local function inside_link(line, col)
  local before = line:sub(1, col - 1)
  local opens = select(2, before:gsub("%[%[", ""))
  local closes = select(2, before:gsub("%]%]", ""))
  return opens > closes
end

-- Process the current buffer: find bare occurrences of automatic_tags in
-- body text and wrap them in [[ ]] links.
local function auto_link()
  local buf = vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)

  local map = parse_automatic_tags(lines)
  if next(map) == nil then
    return
  end

  -- Sort words longest first — prevents "John" from breaking "Johnny".
  local words = vim.tbl_keys(map)
  table.sort(words, function(a, b)
    return #a > #b
  end)

  local body = body_start_line(lines)

  for i = body, #lines do
    local line = lines[i]
    local modified = false

    for _, word in ipairs(words) do
      local pat = escape_pattern(word)
      local target = map[word]
      local pos = 1

      while pos <= #line do
        local s, e = line:find(pat, pos)
        if not s then
          break
        end

        -- Word-boundary check.
        local prev_char = s > 1 and line:sub(s - 1, s - 1) or " "
        local next_char = e < #line and line:sub(e + 1, e + 1) or " "

        if prev_char:match("[%w_%-]") or next_char:match("[%w_%-]") then
          -- Part of a larger word — skip.
          pos = e + 1
        elseif inside_link(line, s) then
          -- Already inside [[...]] — skip.
          pos = e + 1
        else
          -- Wrap: [[target|word]] (display stays as word, links to target),
          -- or just [[word]] when target == word.
          if target == word then
            line = line:sub(1, s - 1) .. "[[" .. word .. "]]" .. line:sub(e + 1)
            pos = s + #word + 4
          else
            line = line:sub(1, s - 1) .. "[[" .. target .. "|" .. word .. "]]" .. line:sub(e + 1)
            pos = s + #target + #word + 5
          end
          modified = true
        end
      end
    end

    if modified then
      vim.api.nvim_buf_set_lines(buf, i - 1, i, false, { line })
    end
  end
end

--- Setup function. Call from init.lua / plugin config.
--- @param opts? { pattern?: string[] }
function M.setup(opts)
  opts = opts or {}
  local pattern = opts.pattern or { "*.md" }

  vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = pattern,
    callback = auto_link,
  })
end

return M
