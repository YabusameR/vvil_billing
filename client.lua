local function result(ok, msg)
    if msg then lib.notify({ title = T('請求書'), description = msg, type = ok and 'success' or 'error' }) end
end

local STATUS = { open = '未払い', processing = '支払い中', paid = '支払い済み', disputed = '異議あり', cancelled = '取り消し', refunded = '返金済み' }

local function write(target, preset)
    local due = {}
    for i, d in ipairs(Config.DueDays) do due[i] = { value = d, label = T('%d日'):format(d) } end
    local input = lib.inputDialog(T('%s への請求書'):format(target.name), {
        { type = 'input', label = T('件名'), default = preset and preset.title, required = true, max = 50 },
        { type = 'number', label = T('金額（$）'), default = preset and preset.amount, required = true, min = 1, max = Config.MaxAmount },
        { type = 'textarea', label = T('内容（なくてもよい）'), max = 300 },
        { type = 'select', label = T('支払い期限'), options = due, default = Config.DueDays[math.min(3, #Config.DueDays)], required = true },
    })
    if input then result(lib.callback.await('vvil_billing:send', false, target.id, input[1], input[2], input[3], input[4])) end
end

local function choosePreset(target, presets)
    if #presets == 0 then return write(target) end
    local options = { { title = T('自由に書く'), icon = 'pen', onSelect = function() write(target) end } }
    for _, p in ipairs(presets) do
        options[#options + 1] = { title = p.title, description = '$' .. p.amount, icon = 'tag', onSelect = function() write(target, p) end }
    end
    lib.registerContext({ id = 'vvil_billing_preset', title = target.name, menu = 'vvil_billing', options = options })
    lib.showContext('vvil_billing_preset')
end

local function showList()
    local rows, options = lib.callback.await('vvil_billing:list', false) or {}, {}
    for _, r in ipairs(rows) do
        options[#options + 1] = {
            title = ('%s  $%d'):format(r.title, r.amount),
            description = ('%s  %s  %s'):format(r.issued, r.overdue and T('期限切れ') or T(STATUS[r.status] or r.status), r.who or ''),
            icon = r.status == 'paid' and 'check' or 'file-invoice-dollar',
            disabled = r.status ~= 'open',
            onSelect = function()
                if lib.alertDialog({ header = T('この請求書を取り消しますか？'), content = ('%s  $%d'):format(r.title, r.amount), cancel = true }) == 'confirm' then
                    result(lib.callback.await('vvil_billing:cancel', false, r.id))
                end
            end,
        }
    end
    if #options == 0 then options[1] = { title = T('まだ請求書はありません'), disabled = true } end
    lib.registerContext({ id = 'vvil_billing_list', title = T('送った請求書'), menu = 'vvil_billing', options = options })
    lib.showContext('vvil_billing_list')
end

local function open()
    local d, err = lib.callback.await('vvil_billing:open', false)
    if not d then return result(false, err) end
    local options = {}
    for _, p in ipairs(d.players) do
        options[#options + 1] = { title = T('%s に請求する'):format(p.name), icon = 'user', onSelect = function() choosePreset(p, d.presets) end }
    end
    if #d.players == 0 then options[1] = { title = T('近くに人がいません'), disabled = true } end
    options[#options + 1] = { title = T('送った請求書'), icon = 'list', arrow = true, onSelect = showList }
    lib.registerContext({ id = 'vvil_billing', title = T('請求書 - %s'):format(d.job or ''), options = options })
    lib.showContext('vvil_billing')
end

for _, c in ipairs(Config.Commands) do
    RegisterCommand(c, open, false)
    TriggerEvent('chat:addSuggestion', '/' .. c, T('近くの人に請求書を送る'))
end
exports('Open', open)
