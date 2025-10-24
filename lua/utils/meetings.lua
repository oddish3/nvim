local M = {}

function M.create_meeting_note()
    -- Get current date
    local date = os.date("%Y-%m-%d")
    
    -- Base directory setup
    local base_dir = "/Users/user/repos/quartz/content/04-projects"
    
    -- Get list of project directories
    local projects = vim.fn.glob(base_dir .. "/*", 0, 1)
    if #projects == 0 then
        vim.notify("No projects found in directory: " .. base_dir, vim.log.levels.ERROR)
        return
    end

    -- Create simple project names for selection
    local project_names = {}
    for _, path in ipairs(projects) do
        table.insert(project_names, vim.fn.fnamemodify(path, ":t"))
    end

    -- Let user select project using vim.ui.select
    vim.ui.select(project_names, {
        prompt = "Select Project:",
        format_item = function(item)
            return "  " .. item
        end,
    }, function(choice)
        if not choice then return end
        
        -- Find full path of selected project
        local project_path = base_dir .. "/" .. choice

        -- ✅ Skip "meeting" subfolder for specific projects
        local meetings_dir
        if choice == "0-daily" or choice == "0-weekly" then
            meetings_dir = project_path
        else
            meetings_dir = project_path .. "/meeting"
        end

        -- Create directory if needed
        vim.fn.mkdir(meetings_dir, "p")

        -- Create file path
        local file_path = meetings_dir .. "/" .. date .. ".md"

        -- Template content
        local template = {
            "# Meeting Notes - " .. date,
            "",
            "## Agenda",
            "- ",
            "",
            "## Action Items",
            "- [ ] ",
            "",
            "## Notes",
            ""
        }

        -- Create file if it doesn't exist
        if vim.fn.filereadable(file_path) == 0 then
            local file = io.open(file_path, "w")
            if file then
                file:write(table.concat(template, "\n"))
                file:close()
                vim.notify("Created meeting note: " .. file_path, vim.log.levels.INFO)
                vim.cmd("e " .. vim.fn.fnameescape(file_path))
            else
                vim.notify("Failed to create file: " .. file_path, vim.log.levels.ERROR)
            end
        else
            vim.notify("Meeting note already exists: " .. file_path, vim.log.levels.WARN)
            vim.cmd("split " .. vim.fn.fnameescape(file_path))
        end
    end)
end

function M.create_meeting_note_with_date()
    -- Base directory setup
    local base_dir = "/Users/user/repos/quartz/content/04-projects"
    
    -- Check if telescope is available
    local has_telescope, telescope = pcall(require, "telescope.builtin")
    local actions = require("telescope.actions")
    local action_state = require("telescope.actions.state")
    local pickers = require("telescope.pickers")
    local finders = require("telescope.finders")
    local conf = require("telescope.config").values
    
    -- Get list of project directories
    local projects = vim.fn.glob(base_dir .. "/*", 0, 1)
    if #projects == 0 then
        vim.notify("No projects found in directory: " .. base_dir, vim.log.levels.ERROR)
        return
    end
    
    -- Create project table for telescope
    local project_items = {}
    for _, path in ipairs(projects) do
        local name = vim.fn.fnamemodify(path, ":t")
        table.insert(project_items, {
            name = name,
            path = path
        })
    end
    
    -- Create project picker with telescope
    pickers.new({}, {
        prompt_title = "Select Project",
        finder = finders.new_table({
            results = project_items,
            entry_maker = function(entry)
                return {
                    value = entry,
                    display = entry.name,
                    ordinal = entry.name,
                }
            end,
        }),
        sorter = conf.generic_sorter({}),
        attach_mappings = function(prompt_bufnr, map)
            actions.select_default:replace(function()
                actions.close(prompt_bufnr)
                local selection = action_state.get_selected_entry()
                local selected_project = selection.value
                
                -- Now create date picker with telescope
                create_date_picker(selected_project)
            end)
            return true
        end,
    }):find()
end

-- Function to create the date picker with telescope
function create_date_picker(project)
    local pickers = require("telescope.pickers")
    local finders = require("telescope.finders")
    local conf = require("telescope.config").values
    local actions = require("telescope.actions")
    local action_state = require("telescope.actions.state")
    
    -- Generate date options
    local date_items = {}
    local today = os.time()
    
    for i = -7, 7 do
        local date_time = today + (i * 86400) -- 86400 seconds in a day
        local date_str = os.date("%Y-%m-%d", date_time)
        local display_str = os.date("%A, %B %d (%Y-%m-%d)", date_time)
        
        -- Mark today
        local today_marker = ""
        if i == 0 then
            today_marker = " (Today)"
        end
        
        table.insert(date_items, {
            date_value = date_str,
            display = display_str .. today_marker,
            sort_key = i + 100 -- Ensure proper sorting (add offset to avoid negative numbers)
        })
    end
    
    -- Create date picker with telescope
    pickers.new({}, {
        prompt_title = "Select Date for " .. project.name,
        finder = finders.new_table({
            results = date_items,
            entry_maker = function(entry)
                return {
                    value = entry,
                    display = entry.display,
                    ordinal = entry.display,
                }
            end,
        }),
        sorter = conf.generic_sorter({}),
        attach_mappings = function(prompt_bufnr, map)
            actions.select_default:replace(function()
                actions.close(prompt_bufnr)
                local selection = action_state.get_selected_entry()
                local selected_date = selection.value.date_value
                
                -- Create or open meeting note
                create_meeting_note(project, selected_date)
            end)
            return true
        end,
    }):find()
end

-- Function to create or open the meeting note
function create_meeting_note(project, date)
    local meetings_dir = project.path .. "/meeting/"
    
    -- Create meetings directory if needed
    vim.fn.mkdir(meetings_dir, "p")
    
    -- Create file path
    local file_path = meetings_dir .. date .. ".md"
    
    -- Template content
    local template = {
        "# Meeting Notes - " .. date,
        "",
        "## Agenda",
        "- ",
        "",
        "## Action Items",
        "- [ ] ",
        "",
        "## Notes",
        ""
    }
    
    -- Create file if it doesn't exist
    if vim.fn.filereadable(file_path) == 0 then
        local file = io.open(file_path, "w")
        if file then
            file:write(table.concat(template, "\n"))
            file:close()
            vim.notify("Created meeting note: " .. file_path, vim.log.levels.INFO)
            
            -- Open the file in a new buffer
            vim.cmd("e " .. vim.fn.fnameescape(file_path))
        else
            vim.notify("Failed to create file: " .. file_path, vim.log.levels.ERROR)
        end
    else
        vim.notify("Opening existing meeting note: " .. file_path, vim.log.levels.INFO)
        vim.cmd("e " .. vim.fn.fnameescape(file_path))
    end
end

-- Create commands and keymaps
vim.api.nvim_create_user_command("MeetingNotes", M.create_meeting_note, {})
vim.api.nvim_create_user_command("MeetingNotesWithDate", M.create_meeting_note_with_date, {})

vim.keymap.set("n", "<leader>mn", "<cmd>MeetingNotes<cr>", { silent = true, desc = "Create meeting note for today" })
vim.keymap.set("n", "<leader>md", "<cmd>MeetingNotesWithDate<cr>", { silent = true, desc = "Create meeting note with date selection" })

return M
