local M = {}

-- Utility: Recursively scan the folder and collect tasks matching the specified pattern
-- Enhanced to store file paths and line numbers, and avoid output files
local function gather_tasks_in_folder(folder_path, task_pattern, output_filenames)
  local tasks = {}
  local uv = vim.loop
  
  local function scan_dir(path)
    local fs, err = uv.fs_scandir(path)
    if not fs then
      vim.notify("Failed to scan directory: " .. path .. " Error: " .. (err or "unknown"), vim.log.levels.ERROR)
      return
    end
    
    while true do
      local name, type = uv.fs_scandir_next(fs)
      if not name then break end
      local full_path = path .. "/" .. name
      
      -- Skip the output files to avoid collecting tasks from them
      if type == "file" and not vim.tbl_contains(output_filenames, name) then
        local file = io.open(full_path, "r")
        if file then
          local line_num = 0
          for line in file:lines() do
            line_num = line_num + 1
            if line:match(task_pattern) then
              -- Store the task along with its source file path and line number
              table.insert(tasks, {
                text = line,
                file_path = full_path,
                line_num = line_num
              })
            end
          end
          file:close()
        else
          vim.notify("Could not open file: " .. full_path, vim.log.levels.WARN)
        end
      elseif type == "directory" then
        scan_dir(full_path)  -- Recursive call
      end
    end
  end
  
  scan_dir(folder_path)
  return tasks
end

-- Utility: Convert a file path to an Obsidian-style wiki link
local function create_obsidian_link(full_path, line_num, base_dir)
  -- Extract the relative path from the base directory
  local rel_path = full_path:gsub(base_dir .. "/", "")
  
  -- Format as an Obsidian link - optionally with line number if provided
  local link_text = rel_path:gsub("%.md$", "")
  local display_name = vim.fn.fnamemodify(full_path, ":t:r") -- Get just the filename without extension
  
  -- Return the formatted link with the display text
  if line_num then
    return "[[" .. link_text .. "#^L" .. line_num .. "|" .. display_name .. "]]"
  else
    return "[[" .. link_text .. "|" .. display_name .. "]]"
  end
end

-- Utility: Write tasks table to an output file with source links
local function write_tasks_to_file(folder_path, tasks, output_filename, base_dir)
  local output_path = folder_path .. "/" .. output_filename
  local output_file = io.open(output_path, "w")
  
  if not output_file then
    vim.notify("Error: Could not open file for writing at " .. output_path, vim.log.levels.ERROR)
    return
  end
  
  -- Header with metadata for Obsidian
  local date_str = os.date("%Y-%m-%d")
  output_file:write("---\n")
  output_file:write("created: ", os.date("%Y-%m-%dT%H:%M:%S"), "\n")
  output_file:write("---\n\n")
  output_file:write("# Task Collection - ", date_str, "\n\n")
  
  -- Group tasks by file
  local tasks_by_file = {}
  for _, task in ipairs(tasks) do
    local file_path = task.file_path
    if not tasks_by_file[file_path] then
      tasks_by_file[file_path] = {}
    end
    table.insert(tasks_by_file[file_path], task)
  end
  
  -- Write tasks grouped by source file
  for file_path, file_tasks in pairs(tasks_by_file) do
    -- Create a link to just the file (no line number)
    local file_link = create_obsidian_link(file_path, nil, base_dir)
    
    output_file:write("## From " .. file_link .. "\n\n")
    
    for _, task in ipairs(file_tasks) do
      -- Create a link to the specific line
      local line_link = create_obsidian_link(task.file_path, task.line_num, base_dir)
      -- Write the task with the source link
      output_file:write("- " .. task.text:gsub("^%s*%- ", "") .. " *(from " .. line_link .. ")*\n")
    end
    output_file:write("\n")
  end
  
  output_file:close()
  vim.cmd("edit " .. vim.fn.fnameescape(output_path))
  vim.notify("Tasks collected and written to " .. output_filename, vim.log.levels.INFO)
end

-- Main function: Select a project folder, scan files for tasks matching a pattern,
-- and write the tasks to a specified output file with source links.
local function select_project_and_collect_tasks(task_pattern, output_filename)
  local base_dir = "/Users/user/repos/quartz/content/04-projects"
  local projects = vim.fn.glob(base_dir .. "/*", 0, 1)
  
  if #projects == 0 then
    vim.notify("No projects found in directory: " .. base_dir, vim.log.levels.ERROR)
    return
  end
  
  -- Build choices with `name` fields
  local project_choices = {}
  for _, path in ipairs(projects) do
    local name = vim.fn.fnamemodify(path, ":t")
    table.insert(project_choices, { name = name })
  end
  
  vim.ui.select(project_choices, {
    prompt = "Select Project:",
    format_item = function(item)
      return "  " .. item.name
    end,
  }, function(choice)
    if not choice then return end
    
    local folder = base_dir .. "/" .. choice.name
    -- Define output files to skip during task collection
    local output_files = {"incomplete_tasks.md", "completed_tasks.md"}
    
    local tasks = gather_tasks_in_folder(folder, task_pattern, output_files)
    
    if vim.tbl_isempty(tasks) then
      vim.notify("No tasks found in " .. folder, vim.log.levels.WARN)
      return
    end
    
    write_tasks_to_file(folder, tasks, output_filename, base_dir)
  end)
end

-- Function to navigate to a specific line in a file when using Neovim
-- Can be called from within Neovim when clicked on a task in the collection
function M.navigate_to_task(file_path, line_num)
  if vim.fn.filereadable(file_path) == 1 then
    vim.cmd("edit " .. vim.fn.fnameescape(file_path))
    if line_num then
      vim.api.nvim_win_set_cursor(0, {line_num, 0})
      vim.cmd("normal! zz") -- Center the screen on the task
    end
  else
    vim.notify("File not found: " .. file_path, vim.log.levels.ERROR)
  end
end

-- Add function to toggle task completion status in the original file
function M.toggle_task_at_cursor()
  local current_line = vim.api.nvim_get_current_line()
  
  -- Check if this is a task collection file and extract the file path and line number
  local file_path, line_num = current_line:match(".*from %[%[(.-)#%^L(%d+).*")
  
  if file_path and line_num then
    -- Convert the relative path to absolute
    local base_dir = "/Users/user/repos/quartz/content/04-projects"
    line_num = tonumber(line_num)
    file_path = base_dir .. "/" .. file_path .. ".md"
    
    -- Open the file and go to the line
    M.navigate_to_task(file_path, line_num)
  else
    -- If we're not in a task collection file, toggle the task status directly
    if current_line:match("^%s*%- %[%s%]") then
      -- Unchecked to checked
      local new_line = current_line:gsub("^(%s*%- %[)%s(%])", "%1x%2")
      vim.api.nvim_set_current_line(new_line)
    elseif current_line:match("^%s*%- %[[xX]%]") then
      -- Checked to unchecked
      local new_line = current_line:gsub("^(%s*%- %[)[xX](%])", "%1 %2")
      vim.api.nvim_set_current_line(new_line)
    end
  end
end

-- Keymap for Incomplete Tasks (<leader>ts)
vim.keymap.set("n", "<leader>ts", function()
  local incomplete_pattern = "^%s*%- %[%s%]"
  local output_filename = "incomplete_tasks.md"
  select_project_and_collect_tasks(incomplete_pattern, output_filename)
end, { desc = "Collect Incomplete Tasks" })

-- Keymap for Completed Tasks (<leader>ta)
vim.keymap.set("n", "<leader>ta", function()
  local complete_pattern = "^%s*%- %[[xX]%]"
  local output_filename = "completed_tasks.md"
  select_project_and_collect_tasks(complete_pattern, output_filename)
end, { desc = "Collect Completed Tasks" })

-- Keymap for toggling task completion (<leader>tt)
vim.keymap.set("n", "<leader>tt", M.toggle_task_at_cursor, { desc = "Toggle Task Completion" })

-- Keymap for navigating to original task (<leader>tj)
vim.keymap.set("n", "<leader>tj", function()
  local current_line = vim.api.nvim_get_current_line()
  local file_path, line_num = current_line:match(".*from %[%[(.-)#%^L(%d+).*")
  
  if file_path and line_num then
    -- Convert the relative path to absolute
    local base_dir = "/Users/user/repos/quartz/content/04-projects"
    M.navigate_to_task(base_dir .. "/" .. file_path .. ".md", tonumber(line_num))
  else
    vim.notify("No task link found in current line", vim.log.levels.WARN)
  end
end, { desc = "Jump to Original Task" })

return M
