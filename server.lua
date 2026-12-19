local last = {}

local function staff(src)
    local job = Bridge.GetJob(src)
    if not job or not job.name or Config.HiddenJobs[job.name] then return nil, T('請求書を出せる職業ではありません') end
    if Config.RequireDuty and not job.onduty then return nil, T('勤務中だけ使えます') end
    return job
end

local function phoneReady() return GetResourceState('sky_phone') == 'started' end

lib.callback.register('vvil_billing:open', function(src)
    local job, err = staff(src)
    if not job then return false, err end
    return { job = job.label, boss = job.isboss, players = Bridge.Nearby(src, Config.Distance),
        presets = Config.Presets[job.name] or Config.Presets[job.type] or {} }
end)

lib.callback.register('vvil_billing:send', function(src, target, title, amount, note, dueDays)
    local job, err = staff(src)
    if not job then return false, err end
    if not phoneReady() then return false, T('スマホが動いていません') end
    if not Bridge.IsNear(src, target, Config.Distance) then return false, T('相手が近くにいません') end
    amount = math.tointeger(tonumber(amount))
    if not amount or amount < 1 or amount > Config.MaxAmount then return false, T('金額は 1〜%d で入れてください'):format(Config.MaxAmount) end
    title = tostring(title or ''):match('^%s*(.-)%s*$')
    note = tostring(note or '')
    if title == '' or #title > 160 or #note > 900 then return false, T('件名か内容の長さが正しくありません') end
    local due
    for _, d in ipairs(Config.DueDays) do if d == tonumber(dueDays) then due = d end end
    if not due then return false, T('期限が正しくありません') end
    if last[src] and os.time() - last[src] < Config.CooldownSeconds then return false, T('少し待ってからもう一度') end
    last[src] = os.time()
    local id, why = exports.sky_phone:CreateInvoice({
        recipientSource = tonumber(target), issuerSource = src, issuerAccount = job.name, issuerLabel = job.label,
        title = title, description = note, amount = amount, dueDays = due,
    })
    if not id then return false, T('請求書を作れませんでした（%s）'):format(tostring(why)) end
    TriggerClientEvent('ox_lib:notify', tonumber(target), { title = job.label, type = 'inform', duration = 8000,
        description = T('請求書が届きました: %s $%d。スマホの請求書アプリで払えます'):format(title, amount) })
    return true, T('請求書を送りました（$%d）'):format(amount)
end)

-- Staff see their own invoices, bosses see the whole job
lib.callback.register('vvil_billing:list', function(src)
    local job = staff(src)
    if not job or not phoneReady() then return {} end
    local sql = [[SELECT i.id, i.title, i.amount, i.status, i.recipient_identifier AS who, DATE_FORMAT(i.issued_at, '%m/%d %H:%i') AS issued,
        (i.status = 'open' AND i.due_at < NOW()) AS overdue FROM sky_phone_billing_invoices i WHERE i.issuer_account = ?]]
    local args = { job.name }
    if not job.isboss then sql = sql .. ' AND i.issuer_identifier = ?' args[2] = Bridge.Identifier(src) end
    local rows = MySQL.query.await(sql .. ' ORDER BY i.issued_at DESC LIMIT 40', args) or {}
    for _, r in ipairs(rows) do
        local online = Bridge.SourceOf(r.who)
        r.who = online and Bridge.CharName(online) or nil
        r.overdue = r.overdue == 1 or r.overdue == true
    end
    return rows
end)

lib.callback.register('vvil_billing:cancel', function(src, id)
    local job, err = staff(src)
    if not job then return false, err end
    if not phoneReady() then return false, T('スマホが動いていません') end
    local row = MySQL.single.await('SELECT issuer_account, issuer_identifier, status FROM sky_phone_billing_invoices WHERE id = ?', { tostring(id) })
    local me = Bridge.Identifier(src)
    if not row or row.issuer_account ~= job.name or (row.issuer_identifier ~= me and not job.isboss) then return false, T('この請求書は取り消せません') end
    if exports.sky_phone:CancelInvoice(tostring(id), me) ~= true then return false, T('もう支払い済みか、取り消し済みです') end
    return true, T('請求書を取り消しました')
end)

-- The phone keeps paid invoices in its own account. Move them to the job's shared account
local function payout()
    if not phoneReady() then return end
    for name in pairs(Bridge.Jobs()) do
        local balance = math.tointeger(tonumber(exports.sky_phone:GetBillingAccountBalance(name)) or 0) or 0
        while balance > 0 do
            local part = math.min(balance, 1000000)   -- sky_phone limits one withdrawal
            if exports.sky_phone:RemoveBillingAccountBalance(name, part) ~= true then break end
            if not Bridge.AddSociety(name, part) then
                MySQL.update.await('UPDATE sky_phone_billing_accounts SET balance = balance + ? WHERE account_key = ?', { part, name })
                break
            end
            balance = balance - part
        end
    end
end

CreateThread(function()
    while true do
        Wait(Config.PayoutInterval * 1000)
        local ok, err = pcall(payout)
        if not ok then print('[vvil_billing] payout: ' .. tostring(err)) end
    end
end)

AddEventHandler('playerDropped', function() last[source] = nil end)
