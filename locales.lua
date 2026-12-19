-- Text shown to players. The Japanese text is the key; add a table here to support another language
Locales = {
    ja = {},
    en = {
        ['請求書'] = 'Invoices',
        ['未払い'] = 'Unpaid',
        ['支払い中'] = 'Processing',
        ['支払い済み'] = 'Paid',
        ['異議あり'] = 'Disputed',
        ['取り消し'] = 'Cancelled',
        ['返金済み'] = 'Refunded',
        ['%d日'] = '%d days',
        ['%s への請求書'] = 'Invoice for %s',
        ['件名'] = 'Title',
        ['金額（$）'] = 'Amount ($)',
        ['内容（なくてもよい）'] = 'Note (optional)',
        ['支払い期限'] = 'Payment term',
        ['自由に書く'] = 'Write your own',
        ['期限切れ'] = 'Overdue',
        ['この請求書を取り消しますか？'] = 'Cancel this invoice?',
        ['まだ請求書はありません'] = 'No invoices yet',
        ['送った請求書'] = 'Sent invoices',
        ['%s に請求する'] = 'Invoice %s',
        ['近くに人がいません'] = 'Nobody is nearby',
        ['請求書 - %s'] = 'Invoices - %s',
        ['近くの人に請求書を送る'] = 'Send an invoice to someone nearby',
        ['請求書を出せる職業ではありません'] = 'Your job cannot send invoices',
        ['勤務中だけ使えます'] = 'You must be on duty',
        ['スマホが動いていません'] = 'The phone is not running',
        ['相手が近くにいません'] = 'That person is not close enough',
        ['金額は 1〜%d で入れてください'] = 'The amount must be 1 to %d',
        ['件名か内容の長さが正しくありません'] = 'The title or note is empty or too long',
        ['期限が正しくありません'] = 'Invalid payment term',
        ['少し待ってからもう一度'] = 'Wait a moment and try again',
        ['請求書を作れませんでした（%s）'] = 'Could not create the invoice (%s)',
        ['請求書が届きました: %s $%d。スマホの請求書アプリで払えます'] = 'New invoice: %s $%d. Pay it in the phone\'s billing app',
        ['請求書を送りました（$%d）'] = 'Invoice sent ($%d)',
        ['この請求書は取り消せません'] = 'You cannot cancel this invoice',
        ['もう支払い済みか、取り消し済みです'] = 'It is already paid or cancelled',
        ['請求書を取り消しました'] = 'Invoice cancelled',
    },
}

function T(key)
    local lang = Locales[Config.Locale] or Locales.en
    return lang[key] or key
end
