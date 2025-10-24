-- plugins for notetaking and knowledge management

return {
  { -- preview equations
    'jbyuki/nabla.nvim',
    -- enabled = false,
    keys = {
      { '<leader>qm', ':lua require"nabla".toggle_virt()<cr>', desc = 'toggle [m]ath equations' },
    },
  },
  { 
  "wellle/targets.vim", 
  "chaoren/vim-wordmotion",
  init = function()
    vim.g.wordmotion_mappings = { e = "k", ge = "gk" }
  end,
  "3rd/diagram.nvim",
  dependencies = {
    "3rd/image.nvim",
  },
  opts = { -- you can just pass {}, defaults below
    events = {
      render_buffer = { "InsertLeave", "BufWinEnter", "TextChanged" },
      clear_buffer = {"BufLeave"},
    },
    renderer_options = {
      mermaid = {
        background = nil, -- nil | "transparent" | "white" | "#hex"
        theme = nil, -- nil | "default" | "dark" | "forest" | "neutral"
        scale = 1, -- nil | 1 (default) | 2  | 3 | ...
        width = nil, -- nil | 800 | 400 | ...
        height = nil, -- nil | 600 | 300 | ...
      },
      plantuml = {
        charset = nil,
      },
      d2 = {
        theme_id = nil,
        dark_theme_id = nil,
        scale = nil,
        layout = nil,
        sketch = nil,
      },
      gnuplot = {
        size = nil, -- nil | "800,600" | ...
        font = nil, -- nil | "Arial,12" | ...
        theme = nil, -- nil | "light" | "dark" | custom theme string
      },
    }
  },
},
  {
    'ggandor/leap.nvim',
    -- enabled = false,
    lazy = false,
  },
  {
    'iamcco/markdown-preview.nvim',
    -- enabled = false,
    cmd = { 'MarkdownPreviewToggle', 'MarkdownPreview', 'MarkdownPreviewStop' },
    build = 'cd app && yarn install',
    init = function()
      vim.g.mkdp_filetypes = { 'markdown' }
    end,
    ft = { 'markdown' },
  },
  {
    dir = '/Users/user/repos/public/zotcite2',
    -- "jalvesaq/zotcite",
    ft = { 'markdown', 'tex' },
    dependencies = {
      'nvim-treesitter/nvim-treesitter',
      'nvim-telescope/telescope.nvim',
    },
    -- lazy = false,
    config = function()
      require('zotcite').setup {
        python_path = 'python3',
        pdf_extractor = 'pdfnotes2.py',
        obsidian_vault_path = '/Users/user/repos/quartz/content/03-references/papers',
        insert_obsidian_link = true,
      }
    end,
  },
  {
    -- "epwalsh/obsidian.nvim",
    dir = '/Users/user/repos/public/obsidian.nvim',
    -- enabled = false,
    cmd = { 'ObsidianNew', 'ObsidianSearch', 'ObsidianQuickSwitch', 'ObsidianFollowLink' },
    -- Load only when explicitly needed or for files in your vault
    event = {
      -- Only load when opening files in your vault paths
      'BufReadPre /Users/user/repos/quartz/content/**.md',
      'BufNewFile /Users/user/repos/quartz/content/**.md',
    },
    version = '*', -- recommended, use latest release instead of latest commit
    lazy = true,
    dependencies = {
      -- Required.
      'nvim-lua/plenary.nvim',
      'hrsh7th/nvim-cmp',
      'nvim-telescope/telescope.nvim',
      'nvim-treesitter/nvim-treesitter',
      -- see below for full list of optional dependencies 👇
    },
    config = function(_, opts)
      -- Setup obsidian.nvim
      require('obsidian').setup(opts)
    end,
    opts = {
      workspaces = {
        {
          name = 'Digital Garden',
          path = '/Users/user/repos/quartz/content',
        },
      },
      -- see below for full list of options 👇
      daily_notes = {
        folder = '04-projects/daily/',
      },
      wiki_link_func = 'use_alias_only',
      completion = {
        -- Set to false to disable completion.
        nvim_cmp = true,
        -- Trigger completion at 2 chars.
        min_chars = 2,
        link_suffix = "",
      },
      ui = {
        enable = false,
      },
      -- Optional, configure key mappings. These are the defaults. If you don't want to set any keymappings this
      -- way then set 'mappings = {}'.
      mappings = {
        -- Overrides the 'gf' mapping to work on markdown/wiki links within your vault.
        ['gf'] = {
          action = function()
            return require('obsidian').util.gf_passthrough()
          end,
          opts = { noremap = false, expr = true, buffer = true },
        },
        -- Toggle check-boxes.
        ['<leader>ch'] = {
          action = function()
            return require('obsidian').util.toggle_checkbox()
          end,
          opts = { buffer = true },
        },
              },

      -- Optional, customize how note IDs are generated given an optional title.
      ---@param title string|nil
      ---@return string
      note_id_func = function(title)
        if title ~= nil then
          -- Transform the title into a valid, slugified file name.
          local slug = title
            :gsub('%s+', '-') -- Replace spaces with hyphens
            :gsub('[^A-Za-z0-9%-]', '') -- Remove non-alphanumeric characters except hyphens
            :lower()
          return slug
        else
          -- If no title is provided, generate a unique identifier using a UUID or random string.
          local suffix = ''
          for _ = 1, 6 do -- Increased length for better uniqueness
            suffix = suffix .. string.char(math.random(97, 122)) -- a-z
          end
          return 'note-' .. suffix
        end
      end,

      -- Optional, customize how note file names are generated given the ID, target directory, and title.
      ---@param spec { id: string, dir: obsidian.Path, title: string|nil }
      ---@return string|obsidian.Path The full path to the new note.
      note_path_func = function(spec)
        local base_dir = spec.dir

        -- Optional: Determine subdirectories based on categories or other metadata.
        -- For simplicity, we'll assume all notes go into a 'Evergreen' folder.
        local evergreen_dir = base_dir

        -- Ensure the Evergreen directory exists.
        -- You might need to add code here to create the directory if it doesn't exist.

        -- Create the full path with the slugified ID and .md extension.
        local path = evergreen_dir / tostring(spec.id)

        return path:with_suffix '.md'
      end,

      -- Optional, boolean or a function that takes a filename and returns a boolean.
      -- `true` indicates that you don't want obsidian.nvim to manage frontmatter.
      disable_frontmatter = false,

      -- Optional, alternatively you can customize the frontmatter data.
      ---@return table
      note_frontmatter_func = function(note)
        -- Add the title of the note as an alias if it exists
        -- if note.title then
        --   note:add_alias(note.title)
        -- end

        -- Get file stats using the correct path
        local file_info = vim.loop.fs_stat(note.path.filename)
        -- Get the seconds from the timestamp tables
        local current_time = (file_info and file_info.mtime and file_info.mtime.sec) or os.time()

        -- Create a normalized title from the ID
        local normalized_title = note.id:gsub('-', ' '):gsub('^%l', string.upper):gsub('%s%l', string.upper)

        -- Initialize with core fields
        local out = {
          id = note.id,
          title = normalized_title, -- Add the normalized title here
          -- aliases = note.aliases,
          tags = note.tags,
          draft = true,
        }

        -- Add any custom metadata fields from the note
        if note.metadata ~= nil and not vim.tbl_isempty(note.metadata) then
          for k, v in pairs(note.metadata) do
            out[k] = v
          end
        end

        -- Check if Creation Date already exists in metadata
        if note.metadata and note.metadata['Creation Date'] then
          -- Use existing Creation Date
          out['date'] = note.metadata['Creation Date']
        else
          -- Set new Creation Date only if it doesn't exist
          out['date'] = os.date('%Y-%m-%dT%H:%M:%S', current_time)
        end

        -- Always update Last Date
        out['Last Date'] = os.date('%Y-%m-%dT%H:%M:%S', current_time)

        return out
      end,

      -- Optional, by default when you use `:ObsidianFollowLink` on a link to an image
      -- file it will be ignored but you can customize this behavior here.
      ---@param img string
      follow_img_func = function(img)
        print('Image path: ' .. img)
        vim.fn.jobstart { 'qlmanage', '-p', img } -- Mac OS quick look preview
        -- vim.fn.jobstart({"xdg-open", url})  -- linux
        -- vim.cmd(':silent exec "!start ' .. url .. '"') -- Windows
      end,

      -- Specify how to handle attachments.
      attachments = {
        -- The default folder to place images in via `:ObsidianPasteImg`.
        -- If this is a relative path it will be interpreted as relative to the vault root.
        -- You can always override this per image by passing a full path to the command instead of just a filename.
        img_folder = 'assets/imgs', -- This is the default

        -- Optional, customize the default name or prefix when pasting images via `:ObsidianPasteImg`.
        ---@return string
        img_name_func = function()
          -- Prefix image names with timestamp.
          return string.format('%s-', os.time())
        end,

        -- A function that determines the text to insert in the note when pasting an image.
        -- It takes two arguments, the `obsidian.Client` and an `obsidian.Path` to the image file.
        -- This is the default implementation.
        ---@param client obsidian.Client
        ---@param path obsidian.Path the absolute path to the image file
        ---@return string
        img_text_func = function(client, path)
          path = client:vault_relative_path(path) or path
          return string.format('![%s](%s)', path.name, path)
        end,
      },
    },
  },
}
