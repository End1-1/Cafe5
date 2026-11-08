#include "c5cashtransfer.h"

#include <QAction>
#include <QDoubleSpinBox>
#include <QGridLayout>
#include <QHBoxLayout>
#include <QJsonArray>
#include <QJsonObject>
#include <QLabel>
#include <QLineEdit>
#include <QMenu>
#include <QPoint>
#include <QPushButton>
#include <QToolButton>
#include <QVBoxLayout>
#include "c5message.h"
#include "c5user.h"
#include "c5utils.h"
#include "ninterface.h"

C5CashTransfer::C5CashTransfer(C5User *user, QWidget *parent)
    : C5Dialog(user, parent)
{
    setWindowTitle(tr("Cash movement"));

    auto *root = new QVBoxLayout(this);

    auto *grid = new QGridLayout();
    grid->setColumnStretch(1, 1);

    grid->addWidget(new QLabel(tr("Source cashbox")), 0, 0);
    mLeSource = new QLineEdit();
    mLeSource->setReadOnly(true);
    grid->addWidget(mLeSource, 0, 1);
    auto *btnSource = new QToolButton();
    btnSource->setText(QStringLiteral("..."));
    grid->addWidget(btnSource, 0, 2);

    grid->addWidget(new QLabel(tr("Balance")), 1, 0);
    mLbBalance = new QLabel(QStringLiteral("—"));
    grid->addWidget(mLbBalance, 1, 1, 1, 2);

    grid->addWidget(new QLabel(tr("Destination cashbox")), 2, 0);
    mLeDest = new QLineEdit();
    mLeDest->setReadOnly(true);
    grid->addWidget(mLeDest, 2, 1);
    auto *btnDest = new QToolButton();
    btnDest->setText(QStringLiteral("..."));
    grid->addWidget(btnDest, 2, 2);

    grid->addWidget(new QLabel(tr("Amount")), 3, 0);
    mAmount = new QDoubleSpinBox();
    mAmount->setDecimals(2);
    mAmount->setMinimum(0.0);
    mAmount->setMaximum(999999999.0);
    grid->addWidget(mAmount, 3, 1, 1, 2);

    grid->addWidget(new QLabel(tr("Comment")), 4, 0);
    mLeComment = new QLineEdit();
    grid->addWidget(mLeComment, 4, 1, 1, 2);

    root->addLayout(grid);
    root->addStretch(1);

    auto *btnRow = new QHBoxLayout();
    btnRow->addStretch(1);
    auto *btnSave = new QPushButton(tr("Save"));
    auto *btnCancel = new QPushButton(tr("Cancel"));
    btnRow->addWidget(btnSave);
    btnRow->addWidget(btnCancel);
    root->addLayout(btnRow);

    connect(btnSource, &QToolButton::clicked, this, &C5CashTransfer::on_btnSource_clicked);
    connect(btnDest, &QToolButton::clicked, this, &C5CashTransfer::on_btnDest_clicked);
    connect(btnSave, &QPushButton::clicked, this, &C5CashTransfer::on_btnSave_clicked);
    connect(btnCancel, &QPushButton::clicked, this, &C5CashTransfer::on_btnCancel_clicked);

    resize(480, 220);
}

C5CashTransfer::~C5CashTransfer()
{
}

void C5CashTransfer::setSourceCashbox(int cashboxId, const QString &name)
{
    mSourceId = cashboxId;
    mSourcePaymentTypeId = 0;
    mLeSource->setText(name);
    loadSourceBalance();
}

void C5CashTransfer::setCurrencyId(int currencyId)
{
    mCurrencyId = currencyId > 0 ? currencyId : 1;
    if (mSourceId > 0 || mSourcePaymentTypeId > 0) {
        loadSourceBalance();
    }
}

void C5CashTransfer::loadSourceBalance()
{
    if (mSourceId <= 0 && mSourcePaymentTypeId <= 0) {
        mLbBalance->setText(QStringLiteral("—"));
        return;
    }
    NInterface::query1(QStringLiteral("/engine/v2/waiter/cashbox/get-cashbox-funds"),
                       mUser->mSessionKey,
                       this,
                       {
                           {QStringLiteral("cashbox_id"), mSourceId},
                           {QStringLiteral("payment_type_id"), mSourcePaymentTypeId},
                           {QStringLiteral("currency_id"), mCurrencyId},
                       },
                       [this](const QJsonObject &jo) {
                           mLbBalance->setText(float_str(jo.value(QStringLiteral("balance")).toDouble(), 2));
                       });
}

void C5CashTransfer::choosePayment(bool source)
{
    NInterface::query(QStringLiteral("/engine/v2/officen/editors/get-all"),
                      mUser->mSessionKey,
                      this,
                      {{QStringLiteral("editor"), QStringLiteral("form_payment_types")}},
                      [this, source](const QJsonObject &jdoc) {
                          QMenu menu;
                          const QJsonArray rows = jdoc.value(QStringLiteral("rows")).toArray();
                          for (const QJsonValue &v : rows) {
                              const QJsonArray r = v.toArray();
                              if (r.size() < 4) {
                                  continue;
                              }
                              const int pt = r.at(0).toVariant().toInt();
                              QString label = r.at(3).toString().trimmed();
                              if (label.isEmpty()) {
                                  label = r.at(1).toString().trimmed();
                              }
                              if (pt <= 0 || label.isEmpty()) {
                                  continue;
                              }
                              QAction *a = menu.addAction(label);
                              a->setData(pt);
                          }
                          if (menu.actions().isEmpty()) {
                              return;
                          }
                          QLineEdit *edit = source ? mLeSource : mLeDest;
                          QAction *picked = menu.exec(edit->mapToGlobal(QPoint(0, edit->height())));
                          if (!picked) {
                              return;
                          }
                          if (source) {
                              mSourceId = 0;
                              mSourcePaymentTypeId = picked->data().toInt();
                          } else {
                              mDestId = 0;
                              mDestPaymentTypeId = picked->data().toInt();
                          }
                          edit->setText(picked->text());
                          if (source) {
                              loadSourceBalance();
                          }
                      },
                      [](const QJsonObject &) { return true; },
                      false);
}

void C5CashTransfer::on_btnSource_clicked()
{
    choosePayment(true);
}

void C5CashTransfer::on_btnDest_clicked()
{
    choosePayment(false);
}

void C5CashTransfer::on_btnSave_clicked()
{
    if (mSourcePaymentTypeId <= 0 && mSourceId <= 0) {
        C5Message::error(tr("Source cashbox is required"));
        return;
    }
    if (mDestPaymentTypeId <= 0 && mDestId <= 0) {
        C5Message::error(tr("Destination cashbox is required"));
        return;
    }
    if (mSourcePaymentTypeId > 0 && mSourcePaymentTypeId == mDestPaymentTypeId) {
        C5Message::error(tr("Source and destination must differ"));
        return;
    }

    const double amount = mAmount->value();
    if (amount <= 0.009) {
        C5Message::error(tr("Amount must be greater than zero"));
        return;
    }

    const QJsonArray items{QJsonObject{
        {QStringLiteral("f_payment_type_id"), mSourcePaymentTypeId},
        {QStringLiteral("amount"), amount},
    }};

    QJsonObject params{
        {QStringLiteral("source_cashbox_id"), mSourceId},
        {QStringLiteral("dest_cashbox_id"), mDestId},
        {QStringLiteral("source_payment_type_id"), mSourcePaymentTypeId},
        {QStringLiteral("dest_payment_type_id"), mDestPaymentTypeId},
        {QStringLiteral("currency_id"), mCurrencyId},
        {QStringLiteral("comment"), mLeComment->text().trimmed()},
        {QStringLiteral("items"), items},
    };

    NInterface::query1(QStringLiteral("/engine/v2/waiter/cashbox/transfer-funds"),
                       mUser->mSessionKey,
                       this,
                       params,
                       [this](const QJsonObject &) {
                           accept();
                       });
}

void C5CashTransfer::on_btnCancel_clicked()
{
    reject();
}
