Config = {}

-- 'en' or 'ja'
Config.Locale = 'en'

-- Commands that open the invoice menu
Config.Commands = { 'invoice', 'bill' }

-- Jobs that cannot send invoices
Config.HiddenJobs = { unemployed = true }

Config.RequireDuty = true
Config.Distance = 6.0              -- how close the customer must be
Config.MaxAmount = 1000000         -- also limited by Config.Billing.MaximumAmount in sky_phone
Config.DueDays = { 1, 3, 7, 14 }   -- selectable payment terms (days)
Config.CooldownSeconds = 5

-- Seconds between transfers of paid invoices to the job's shared account
Config.PayoutInterval = 60

-- Price lists by job name or job type. Staff can still type any title and amount
Config.Presets = {
    leo = {
        { title = 'Speeding', amount = 500 },
        { title = 'Illegal parking', amount = 300 },
        { title = 'Reckless driving', amount = 1500 },
    },
    ems = {
        { title = 'Treatment', amount = 500 },
        { title = 'Emergency transport', amount = 1000 },
    },
    mechanic = {
        { title = 'Repair', amount = 800 },
        { title = 'Towing', amount = 500 },
    },
    taxi = {
        { title = 'Taxi fare', amount = 300 },
    },
}
