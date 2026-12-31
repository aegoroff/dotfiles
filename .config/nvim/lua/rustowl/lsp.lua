-- Override rustowl's LSP helper to use client:notify on Neovim 0.12+.
-- Upstream checks debug.getinfo().nparams and falls back to deprecated client.notify.

local M = {}

---@param filter? vim.lsp.get_clients.Filter
---@return vim.lsp.Client[]
M.get_rustowl_clients = function(filter)
  filter = vim.tbl_deep_extend("force", filter or {}, {
    name = "rustowl",
  })
  return vim.lsp.get_clients(filter)
end

---@param client vim.lsp.Client
---@param root_dir string
---@return boolean
local function is_in_workspace(client, root_dir)
  if not client.workspace_folders then
    return false
  end
  for _, dir in ipairs(client.workspace_folders) do
    if (root_dir .. "/"):sub(1, #dir.name + 1) == dir.name .. "/" then
      return true
    end
  end
  return false
end

---@param client vim.lsp.Client
---@param root_dir string
local function notify_workspace_folder(client, root_dir)
  if is_in_workspace(client, root_dir) then
    return
  end
  local workspace_folder = { uri = vim.uri_from_fname(root_dir), name = root_dir }
  local params = {
    event = {
      added = { workspace_folder },
      removed = {},
    },
  }
  client:notify("workspace/didChangeWorkspaceFolders", params)
  if not client.workspace_folders then
    client.workspace_folders = {}
  end
  table.insert(client.workspace_folders, workspace_folder)
  client.config.workspace_folders = client.workspace_folders
end

---@return integer|nil
M.start = function()
  local config = require "rustowl.config"
  local root_dir = config.client.root_dir()
  if not root_dir then
    vim.schedule(function()
      vim.notify("rustowl: Failed to detect root_dir.", vim.log.levels.ERROR)
    end)
    return
  end

  for _, client in ipairs(M.get_rustowl_clients()) do
    if not client:is_stopped() then
      notify_workspace_folder(client, root_dir)
      vim.lsp.buf_attach_client(0, client.id)
      return client.id
    end
  end

  -- Neovim initializes the first workspace folder from root_dir.
  return vim.lsp.start(vim.tbl_extend("force", config.client, { root_dir = root_dir }))
end

M.stop = function()
  for _, client in ipairs(M.get_rustowl_clients()) do
    if not client:is_stopped() then
      client:stop()
    end
  end
end

M.restart = function()
  if #M.get_rustowl_clients() > 0 and vim.fn.exists ":lsp" == 2 then
    -- Let Neovim reattach every buffer after the previous client exits.
    vim.cmd "lsp restart rustowl"
    return
  end
  M.stop()
  M.start()
end

return M
