#include "dlgcashbox.h"
#include "ui_dlgcashbox.h"
#include "c5codenameselectorfunctions.h"
#include "c5message.h"
#include "c5user.h"
#include "dict_payment_type.h"
#include "ninterface.h"
#include <QJsonArray>
#include <QJsonObject>

DlgCashbox::DlgCashbox(C5User *user, int id, QWidget *parent)
    : QDialog(parent)
    , ui(new Ui::DlgCashbox)
    , mUser(user)
    , mId(id)
{
    ui->setupUi(this);
    ui->wCurrency->selectorCallback = currencyItemSelector;
    ui->btnDelete->setVisible(false);
    setWindowTitle(mId > 0 ? tr("Edit cashbox") : tr("New cashbox"));

    connect(ui->buttonBox, &QDialogButtonBox::accepted, this, &DlgCashbox::trySave);
    connect(ui->buttonBox, &QDialogButtonBox::rejected, this, &QDialog::reject);
    connect(ui->btnDelete, &QPushButton::clicked, this, &DlgCashbox::tryDelete);
    ui->cbFiscalTender->addItem(tr("Cash"), PAYMENT_TYPE_CASH);
    ui->cbFiscalTender->addItem(tr("Card"), PAYMENT_TYPE_CARD);
    ui->cbFiscalTender->addItem(tr("Idram"), PAYMENT_TYPE_IDRAM);
    ui->cbFiscalTender->addItem(tr("Prepaid"), PAYMENT_TYPE_PREPAID);
    ui->cbFiscalTender->addItem(tr("Telcell"), PAYMENT_TYPE_TELCELL);
    ui->cbFiscalTender->addItem(tr("Do not send to fiscal"), 0);
    connect(ui->chIsCash, &QCheckBox::toggled, this, [this](bool on) {
        if (on) {
            const int cashIndex = ui->cbFiscalTender->findData(PAYMENT_TYPE_CASH);
            if (cashIndex >= 0) {
                ui->cbFiscalTender->setCurrentIndex(cashIndex);
            }
        }
        ui->cbFiscalTender->setEnabled(!on && mId != PAYMENT_TYPE_CASH);
    });

    loadData();
}

DlgCashbox::~DlgCashbox()
{
    delete ui;
}

void DlgCashbox::applyRow(const QJsonObject &row)
{
    mId = row.value(QStringLiteral("f_id")).toInt(mId);
    ui->leName->setText(row.value(QStringLiteral("f_name")).toString());
    ui->wCurrency->setCodeAndName(row.value(QStringLiteral("f_currency_id")).toInt(1),
                                  row.value(QStringLiteral("f_currency_name")).toString());
    ui->cbPayment->clear();
    const int currentType = row.value(QStringLiteral("f_payment_type_id")).toInt(1);
    for (const QJsonValue &v : row.value(QStringLiteral("f_payment_types")).toArray()) {
        const QJsonObject t = v.toObject();
        ui->cbPayment->addItem(t.value(QStringLiteral("f_name")).toString(), t.value(QStringLiteral("f_id")).toInt());
    }
    const int typeIndex = ui->cbPayment->findData(currentType);
    if (typeIndex >= 0) {
        ui->cbPayment->setCurrentIndex(typeIndex);
    }
    ui->chWaiter->setChecked(row.value(QStringLiteral("f_waiter")).toInt(1) != 0);
    const bool builtInCash = mId == PAYMENT_TYPE_CASH;
    ui->chIsCash->setChecked(builtInCash || row.value(QStringLiteral("f_is_cash")).toInt(mId <= 0 ? 1 : 0) != 0);
    ui->chIsCash->setEnabled(!builtInCash);
    const int fiscalTender = ui->chIsCash->isChecked()
                                 ? PAYMENT_TYPE_CASH
                                 : row.value(QStringLiteral("f_fiscal_tender")).toInt(0);
    int fiscalIndex = ui->cbFiscalTender->findData(fiscalTender);
    if (fiscalIndex < 0) {
        fiscalIndex = ui->cbFiscalTender->findData(0);
    }
    ui->cbFiscalTender->setCurrentIndex(fiscalIndex);
    ui->cbFiscalTender->setEnabled(!ui->chIsCash->isChecked());
    ui->sbQueue->setValue(qMax(0, row.value(QStringLiteral("f_queue")).toInt(0)));
    const bool transfer = mId == PAYMENT_TYPE_BANK || mId == PAYMENT_TYPE_BANK2 || mId == PAYMENT_TYPE_BANK3;
    ui->labelRequirePartner->setVisible(transfer);
    ui->chRequirePartner->setVisible(transfer);
    ui->chRequirePartner->setChecked(row.value(QStringLiteral("f_require_partner")).toInt(0) != 0);
    const bool canShow = builtInCash || row.value(QStringLiteral("f_can_show_in_cashbox")).toInt(1) != 0;
    ui->labelShowInCashbox->setVisible(canShow);
    ui->chShowInCashbox->setVisible(canShow);
    if (builtInCash) {
        ui->chShowInCashbox->setChecked(true);
        ui->chShowInCashbox->setEnabled(false);
    } else {
        ui->chShowInCashbox->setEnabled(true);
        ui->chShowInCashbox->setChecked(row.value(QStringLiteral("f_show_in_cashbox")).toInt(0) != 0);
    }
}

void DlgCashbox::loadData()
{
    NInterface::query1(QStringLiteral("/engine/v2/officen/editors/get-item"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("editor"), QStringLiteral("form_cashboxes")},
                        {QStringLiteral("id"), mId}},
                       [this](const QJsonObject &jdoc) {
                           applyRow(jdoc.value(QStringLiteral("row")).toObject());
                       });
}

void DlgCashbox::trySave()
{
    const QString name = ui->leName->text().trimmed();
    if (name.isEmpty()) {
        C5Message::error(tr("Name is required"));
        return;
    }

    const int currencyId = ui->wCurrency->value();
    if (currencyId <= 0) {
        C5Message::error(tr("Currency is required"));
        return;
    }
    NInterface::query(QStringLiteral("/engine/v2/officen/editors/save"),
                      mUser->mSessionKey,
                      this,
                      {
                          {QStringLiteral("editor"), QStringLiteral("form_cashboxes")},
                          {QStringLiteral("f_id"), mId},
                          {QStringLiteral("f_name"), name},
                          {QStringLiteral("f_currency_id"), currencyId},
                          {QStringLiteral("f_waiter"), ui->chWaiter->isChecked() ? 1 : 0},
                          {QStringLiteral("f_is_cash"), (mId == PAYMENT_TYPE_CASH || ui->chIsCash->isChecked()) ? 1 : 0},
                          {QStringLiteral("f_fiscal_tender"), ui->chIsCash->isChecked() ? PAYMENT_TYPE_CASH : ui->cbFiscalTender->currentData().toInt()},
                          {QStringLiteral("f_queue"), ui->sbQueue->value()},
                          {QStringLiteral("f_require_partner"), ui->chRequirePartner->isChecked() ? 1 : 0},
                          {QStringLiteral("f_show_in_cashbox"), (mId == PAYMENT_TYPE_CASH || ui->chShowInCashbox->isChecked()) ? 1 : 0},
                      },
                      [this](const QJsonObject &jdoc) {
                          mId = jdoc.value(QStringLiteral("f_id")).toInt(mId);
                          accept();
                      },
                      [](const QJsonObject &) { return false; },
                      true);
}

void DlgCashbox::tryDelete()
{
    if (mId <= 0) {
        return;
    }

    if (C5Message::question(tr("Delete selected cashbox?")) != QDialog::Accepted) {
        return;
    }

    NInterface::query(QStringLiteral("/engine/v2/officen/editors/remove"),
                      mUser->mSessionKey,
                      this,
                      {{QStringLiteral("editor"), QStringLiteral("form_cashboxes")},
                       {QStringLiteral("f_id"), mId}},
                      [this](const QJsonObject &) { accept(); },
                      [](const QJsonObject &) { return false; },
                      true);
}
