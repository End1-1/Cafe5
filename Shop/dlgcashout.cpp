#include "dlgcashout.h"
#include "c5cashoperationtypes.h"
#include "c5message.h"
#include "c5user.h"
#include "dict_payment_type.h"
#include "ninterface.h"
#include "struct_workstationitem.h"
#include "ui_dlgcashout.h"
#include "working.h"
#include <QValidator>

DlgCashout::DlgCashout(C5User *user)
    : C5ShopDialog(user)
    , ui(new Ui::DlgCashout)
{
    ui->setupUi(this);
    ui->leAmount->setValidator(new QDoubleValidator(0, 99999999, 2));
}

DlgCashout::~DlgCashout()
{
    delete ui;
}

void DlgCashout::on_btnCancel_clicked()
{
    reject();
}

void DlgCashout::on_btnSave_clicked()
{
    if (ui->leAmount->getDouble() < 0.001) {
        C5Message::error(tr("What did you try to save?"));
        return;
    }

    const QString comment = ui->tePurpose->toPlainText().trimmed();
    if (comment.isEmpty()) {
        C5Message::error(tr("Please, explain your spend"));
        return;
    }

    const int cashboxId = mWorkStation.cashboxId();
    if (cashboxId <= 0) {
        C5Message::error(tr("Cashbox is not configured for this workstation."));
        return;
    }

    Working *w = Working::working();
    if (!w || !w->hasActiveSession()) {
        C5Message::error(tr("No active cashbox session"));
        return;
    }

    NInterface::query1(QStringLiteral("/engine/v2/waiter/cashbox/move-money"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("cashbox_id"), cashboxId},
                        {QStringLiteral("f_order_id"), QString()},
                        {QStringLiteral("f_operation_type"), CASH_OP_TOTAL_EXPENSES},
                        {QStringLiteral("f_payment_type_id"), PAYMENT_TYPE_CASH},
                        {QStringLiteral("f_debit"), 0},
                        {QStringLiteral("f_credit"), ui->leAmount->getDouble()},
                        {QStringLiteral("f_comment"), comment}},
                       [this](const QJsonObject &) {
                           accept();
                       });
}
