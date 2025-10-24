return {
  -- dashboard to greet
  {
    'goolord/alpha-nvim',
    event = 'VimEnter',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function()
      local alpha = require 'alpha'
      local dashboard = require 'alpha.themes.dashboard'

      -- Set header
      -- dashboard.section.header.val = {}

      -- Set menu
      dashboard.section.buttons.val = {
        dashboard.button('e', '  > New file', ':ene <BAR> startinsert <CR>'),
        dashboard.button('f', '󰈞  > Find files', ':Telescope find_files cwd=%:p:h<CR>'),
        dashboard.button('r', '  > Recent', ':Telescope oldfiles<CR>'),
        -- dashboard.button('r', '  > Recent', ':Telescope oldfiles cwd=%:p:h<CR>'),
        dashboard.button('s', '  > Settings', ':e $MYVIMRC | :cd %:p:h<cr>'),
        dashboard.button('q', '󰅚  > Quit NVIM', ':qa<CR>'),
      }

      local fortune = require 'alpha.fortune'
      dashboard.section.footer.val = fortune {
        fortune_list = {
          { 'You otter be proud of yourself!', '', '— 🦦' },
          { 'Hello from the otter slide!', '', '— Otterdele' },
          { 'To otter space!', '', '— 🦦' },
          { "What if I say I'm not like the otters?", '', '— Foo Fighters' },
          { 'Nothing is im-paw-sible 🐾', '', '— 🐕' },
        },
      }

      -- Send config to alpha
      alpha.setup(dashboard.opts)
    end,
  },
}
