-- The wrapper starts Nvim with -u, which skips the startup 'exrc' step.
-- Load trusted project-local files the same way Nvim's own exrc loader does.
if not vim.o.exrc then
  return
end

local files = vim.fs.find({ ".nvim.lua", ".nvimrc", ".exrc" }, {
  type = "file",
  upward = true,
  limit = math.huge,
})

for _, file in ipairs(files) do
  -- vim.secure.read returns nil until the user approves the file with :trust.
  local trusted = vim.secure.read(file)
  if trusted then
    if vim.endswith(file, ".lua") then
      assert(loadstring(trusted, "@" .. file))()
    else
      vim.api.nvim_exec2(trusted, {})
    end
  end

  -- An exrc file can unset 'exrc' to stop the search in parent directories.
  if not vim.o.exrc then
    break
  end
end
