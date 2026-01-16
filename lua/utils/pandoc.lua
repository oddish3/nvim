-- lua/utils/pandoc.lua
local M = {}

-- 1. CENTRAL CONFIGURATION
local config = {
    scripts_dir = "/Users/user/repos/scripts/",
    bib     = "/Users/user/repos/quartz/content/bib.bib",
    ref_doc = "/Users/user/Documents/reference.docx",
}

-- 2. DEFINE YOUR BLOCKS
-- These are the "lego blocks" you can mix and match.
-- 'cmd' can be a string or a function that returns a string (for dynamic paths)
local modules = {
    { id = "dates",   name = "Remove Dates",     cmd = "--lua-filter=" .. config.scripts_dir .. "remove-dates.lua", default = true },
    { id = "include", name = "Include Files",    cmd = "--lua-filter=" .. config.scripts_dir .. "include-files.lua", default = false },
    { id = "cites",   name = "Citations (Bib)",  cmd = "--citeproc --bibliography=" .. config.bib, default = false },
    { id = "respath", name = "Resource Path",    cmd = function() return "--resource-path=" .. vim.fn.expand("%:p:h") end, default = true },
    -- This one only shows up if we are building a docx
    { id = "refdoc",  name = "Reference Docx",   cmd = "--reference-doc=" .. config.ref_doc, default = false, only_for = { "docx" } },
}

-- Helper: Run command
local function run_term(cmd)
    vim.cmd(string.format('TermExec cmd=\'%s\'', cmd))
end

-- 3. THE INTERACTIVE BUILDER
M.ui_build = function(target_ext)
    -- 1. IF NO FORMAT SPECIFIED, ASK FOR IT
    if not target_ext then
        local formats = { "docx", "pdf", "html", "md", "tex" }
        vim.ui.select(formats, { prompt = "Select Output Format:" }, function(choice)
            if choice then M.ui_build(choice) end
        end)
        return
    end
    
    -- 2. FILTER MODULES FOR THIS FORMAT
    local active_modules = {}
    local state = {}
    
    for _, mod in ipairs(modules) do
        -- Check if this module is allowed for the current format
        local allowed = true
        if mod.only_for then
            allowed = false
            for _, fmt in ipairs(mod.only_for) do
                if fmt == target_ext then allowed = true break end
            end
        end

        if allowed then
            table.insert(active_modules, mod)
            state[mod.id] = mod.default
        end
    end

    -- 3. THE RECURSIVE MENU
    local function show_menu()
        local menu_items = {}
        table.insert(menu_items, "🚀 EXECUTE (" .. target_ext .. ")")
        
        for _, mod in ipairs(active_modules) do
            local checkbox = state[mod.id] and "[x] " or "[ ] "
            table.insert(menu_items, checkbox .. mod.name)
        end

        vim.ui.select(menu_items, { prompt = "Build Options (" .. target_ext .. "):" }, function(choice, idx)
            if not choice then return end

            -- Execute
            if idx == 1 then
                local file = vim.fn.expand("%:p")
                local out  = vim.fn.expand("%:p:r") .. "." .. target_ext
                
                -- Safety Check
                if file == out then
                    vim.notify("Safety Stop: Input == Output", vim.log.levels.ERROR)
                    return
                end

                local args = ""
                for _, mod in ipairs(active_modules) do
                    if state[mod.id] then
                        local arg = (type(mod.cmd) == "function") and mod.cmd() or mod.cmd
                        args = args .. " " .. arg
                    end
                end
                
                local cmd = string.format('pandoc "%s" -o "%s" %s', file, out, args)
                vim.cmd('TermExec cmd=\'' .. cmd .. '\'')
                return
            end

            -- Toggle
            local mod = active_modules[idx - 1]
            state[mod.id] = not state[mod.id]
            vim.schedule(show_menu)
        end)
    end

    show_menu()
end

-- FUNCTION 1: Safe Pandoc Conversion
-- Prevents overwriting if input file == output file
M.convert = function(target_ext, opts)
    opts = opts or {}
    
    local file_path = vim.fn.expand("%:p")
    local file_root = vim.fn.expand("%:p:r")
    local out_file  = file_root .. "." .. target_ext

    -- 🛑 SAFETY CHECK 🛑
    if file_path == out_file then
        vim.notify("ABORTING: Source and Destination are the same file! (" .. target_ext .. ")", vim.log.levels.ERROR)
        return
    end

    -- Construct base Pandoc command
    local cmd = string.format('pandoc "%s" -o "%s"', file_path, out_file)

    -- Add standard date removal filter (used in almost all your maps)
    if not opts.skip_date_filter then
        cmd = cmd .. " --lua-filter=" .. config.scripts_dir .. "remove-dates.lua"
    end

    -- Add extra args (other filters, bibliography, etc)
    if opts.extra_args then
        cmd = cmd .. " " .. opts.extra_args
    end

    -- Run it
    run_term(cmd)
    vim.notify("Converting to " .. target_ext .. "...", vim.log.levels.INFO)
end

-- FUNCTION 2: Python Utility Runner
-- Runs your python scripts on the current file
M.run_script = function(script_name, mode)
    local file_path = vim.fn.expand("%:p")
    local script_full = config.scripts_dir .. script_name

    local cmd = ""

    if mode == "citations" then
        -- Arg 1: file, Arg 2: master bib
        cmd = string.format('python3 %s "%s" "%s"', script_full, file_path, config.bib_file)
    
    elseif mode == "table_xml" then
        -- Arg 1: file, Arg 2: xml output
        local xml_file = vim.fn.expand("%:p:r") .. ".xml"
        cmd = string.format('python3 %s "%s" "%s"', script_full, file_path, xml_file)
    
    elseif mode == "splitter" then
        -- Arg 1: file, Arg 2: file (In-place edit)
        -- Note: We do NOT use the safety check here as this seems to be an intentional split/overwrite
        cmd = string.format('python3 %s "%s" "%s"', script_full, file_path, file_path)
    end

    run_term(cmd)
end

return M
