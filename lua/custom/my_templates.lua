local M = {}

local template_dir = vim.fn.expand('~/vault/_Templates/')
local vault_dir = vim.fn.expand('~/vault/')

-- 前日のノートから特定のセクションを抽出する関数
local function get_yesterday_section(section_name)
    local yesterday = os.date('%Y-%m-%d', os.time() - 24 * 60 * 60)
    local yesterday_file = vault_dir .. 'diary/Diary/' .. yesterday .. '.md'
    
    local f = io.open(yesterday_file, 'r')
    if not f then return '- 前日のノートがありません' end
    local content = f:read('*all')
    f:close()

    -- Luaのパターンでは \n を含むマッチングが難しいため、一旦改行をプレースホルダーに置換
    local safe_content = content:gsub('\n', '___NL___')
    local pattern = '# ' .. section_name .. '___NL___%s*(.-)%s*___NL___#'
    local match = safe_content:match(pattern)
    
    -- ファイル末尾のセクションも考慮
    if not match then
        pattern = '# ' .. section_name .. '___NL___%s*(.-)%s*$'
        match = safe_content:match(pattern)
    end
    
    if match and match ~= '' then
        return match:gsub('___NL___', '\n'):gsub('^%s*(.-)%s*$', '%1')
    else
        return '- 前日の' .. section_name .. 'は見つかりませんでした'
    end
end

-- テンプレート内のスクリプトを処理する関数
local function process_template_logic(content)
    -- 1. {{date}} の置換
    local date = os.date('%Y-%m-%d')
    content = content:gsub('{{date}}', date)

    -- 2. Templaterのタグ (<%* ... %>) を探す
    -- Luaのパターンでは %% はリテラルの % を指す
    -- マッチさせるターゲット: <%* ... %>
    -- パターン: <%%%*.-%%>
    
    if content:match('<%%%*.-tp%.date%.now.-%%>') then
        local yesterday_goal = get_yesterday_section('明日の目標')
        -- 改行が含まれる場合、gsubの置換先に % があるとエラーになるため、
        -- 安全な関数による置換を行う
        content = content:gsub('<%%%*.-%%>', function() return yesterday_goal end)
    end

    return content
end

local function create_note(template_name, new_file_path, rel_path)
    local template_path = template_dir .. template_name
    
    local dir = vim.fn.fnamemodify(new_file_path, ':h')
    if vim.fn.isdirectory(dir) == 0 then vim.fn.mkdir(dir, 'p') end

    if vim.fn.filereadable(new_file_path) == 1 then
        vim.cmd('edit ' .. new_file_path)
        return
    end

    local f = io.open(template_path, 'r')
    if not f then
        print('Error: Template not found: ' .. template_path)
        return
    end
    local raw_content = f:read('*all')
    f:close()

    local processed_content = process_template_logic(raw_content)

    local out = io.open(new_file_path, 'w')
    if out then
        out:write(processed_content)
        out:close()
    end
    
    vim.cmd('edit ' .. new_file_path)
    print('Created note: ' .. rel_path)
end

function M.create()
    local has_telescope, builtin = pcall(require, 'telescope.builtin')
    if not has_telescope then return end
    
    local current_dir = vim.fn.expand('%:p:h'):gsub('^oil://', '')
    if current_dir == '' or current_dir == '.' then current_dir = vault_dir end
    current_dir = current_dir .. '/'

    local actions = require('telescope.actions')
    local action_state = require('telescope.actions.state')

    builtin.find_files({
        prompt_title = 'Select Template',
        cwd = template_dir,
        attach_mappings = function(prompt_bufnr, map)
            actions.select_default:replace(function()
                local selection = action_state.get_selected_entry()
                actions.close(prompt_bufnr)
                if not selection then return end

                local short_dir = current_dir:gsub(vim.fn.expand('~'), '~')
                vim.ui.input({ prompt = 'New file name in ' .. short_dir .. ': ' }, function(input)
                    if not input or input == '' then return end
                    if not input:match('%.md$') then input = input .. '.md' end
                    create_note(selection.value, current_dir .. input, input)
                end)
            end)
            return true
        end,
    })
end

function M.daily_note()
    local date = os.date('%Y-%m-%d')
    create_note('diary_template.md', vault_dir .. 'diary/Diary/' .. date .. '.md', 'diary/Diary/' .. date .. '.md')
end

vim.keymap.set('n', '<leader>nt', M.create, { desc = '[N]ew from [T]emplate' })
vim.keymap.set('n', '<leader>dn', M.daily_note, { desc = '[D]aily [N]ote' })

return M
