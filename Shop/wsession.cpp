#include "wsession.h"
#include "c5message.h"
#include "c5permissions.h"
#include "c5user.h"
#include "dqty.h"
#include "ninterface.h"
#include "struct_workstationitem.h"
#include "ui_wsession.h"
#include <QShowEvent>

WSession::WSession(C5User *user, QWidget *parent)
    : QWidget(parent)
    , ui(new Ui::WSession)
    , mUser(user)
{
    ui->setupUi(this);
    ui->lbStaff->setText(user->shortFullName());
    setup();
}

WSession::~WSession()
{
    delete ui;
}

void WSession::showEvent(QShowEvent *e)
{
    QWidget::showEvent(e);

    if (e->spontaneous()) {
        return;
    }

    checkStatus();
}

void WSession::checkStatus()
{
    if (mFinished || mOpening) {
        return;
    }

    const int cashboxId = mWorkStation.cashboxId();

    if (cashboxId <= 0) {
        ui->lbCashboxClosed->setText(tr("Cashbox is not configured for this workstation."));
        ui->btnOpenCashbox->setEnabled(false);
        return;
    }

    NInterface::query1(QStringLiteral("/engine/v2/waiter/cashbox/check-status"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("cashbox_id"), cashboxId}},
                       [this](const QJsonObject &jdoc) {
                           if (mFinished || mOpening) {
                               return;
                           }

                           mCashboxData = jdoc.value(QStringLiteral("cashbox_session")).toObject();
                           setup();

                           if (mCashboxData.value(QStringLiteral("f_id")).toInt() > 0) {
                               finishSessionOpen();
                           }
                       });
}

void WSession::on_btnOpenCashbox_clicked()
{
    if (mFinished || mOpening) {
        return;
    }

    if (C5Message::question(tr("Open new cashbox session")) != QDialog::Accepted) {
        return;
    }

    double amountOpen = 0;
    const bool cashCounted = mWorkStation.data.value(QStringLiteral("input_cashbox_amount_before_close")).toBool();
    if (cashCounted) {
        amountOpen = DQty::getQty(tr("Cash in drawer"), 0, this);
        if (amountOpen < 0) {
            return;
        }
    }

    mOpening = true;
    ui->btnOpenCashbox->setEnabled(false);

    QJsonObject openParams;
    openParams[QStringLiteral("cashbox_id")] = mWorkStation.cashboxId();
    openParams[QStringLiteral("amount_open")] = amountOpen;
    if (cashCounted) {
        openParams[QStringLiteral("cash_counted")] = true;
    }

    NInterface::query1(QStringLiteral("/engine/v2/waiter/cashbox/open"),
                       mUser->mSessionKey,
                       this,
                       openParams,
                       [this](const QJsonObject &jdoc) {
                           if (mFinished) {
                               return;
                           }

                           mCashboxData = jdoc.value(QStringLiteral("cashbox_session")).toObject();
                           mOpenReconcile = QJsonObject();

                           const QJsonObject reconcile = jdoc.value(QStringLiteral("open_reconcile")).toObject();
                           const double diffRaw = reconcile.value(QStringLiteral("f_amount_difference_raw")).toVariant().toDouble();
                           if (qAbs(diffRaw) > 0.009) {
                               mOpenReconcile = reconcile;
                               C5Message::info((diffRaw > 0 ? tr("Cash Overage") : tr("Cash Shortage")) + ": "
                                               + reconcile.value(QStringLiteral("f_amount_difference")).toString());
                           }

                           if (mCashboxData.value(QStringLiteral("f_id")).toInt() > 0) {
                               finishSessionOpen();
                           } else {
                               mOpenReconcile = QJsonObject();
                               mOpening = false;
                               setup();
                           }
                       });
}

void WSession::finishSessionOpen()
{
    if (mFinished) {
        return;
    }

    mFinished = true;
    mOpening = true;
    ui->btnOpenCashbox->setEnabled(false);
    QJsonObject payload = mCashboxData;
    if (!mOpenReconcile.isEmpty()) {
        payload.insert(QStringLiteral("open_reconcile"), mOpenReconcile);
    }
    emit sessionOpened(payload);
}

void WSession::setup()
{
    if (mFinished) {
        return;
    }

    const bool hasSession = mCashboxData.value(QStringLiteral("f_id")).toInt() > 0;
    ui->btnOpenCashbox->setEnabled(!hasSession && !mOpening && mUser->check(cp_t5_waiter_open_close_shift));
}
