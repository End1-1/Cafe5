#include "dlgstorage.h"
#include "ui_dlgstorage.h"
#include "c5message.h"
#include "c5user.h"
#include "c5utils.h"
#include "dlgconfirmnumber.h"
#include "ninterface.h"
#include <QComboBox>
#include <QJsonArray>
#include <QJsonObject>
#include <QSignalBlocker>

DlgStorage::DlgStorage(C5User *user, int id, QWidget *parent)
    : QDialog(parent)
    , ui(new Ui::DlgStorage)
    , mUser(user)
    , mId(id)
{
    ui->setupUi(this);
    ui->btnDelete->setVisible(mId > 0);
    setWindowTitle(mId > 0 ? tr("Edit storage") : tr("New storage"));

    connect(ui->buttonBox, &QDialogButtonBox::accepted, this, &DlgStorage::trySave);
    connect(ui->buttonBox, &QDialogButtonBox::rejected, this, &QDialog::reject);
    connect(ui->btnDelete, &QPushButton::clicked, this, &DlgStorage::tryDelete);

    loadData();
}

DlgStorage::~DlgStorage()
{
    delete ui;
}

void DlgStorage::fillStates(const QJsonArray &states, int selectedId)
{
    const QSignalBlocker blocker(ui->cbState);
    ui->cbState->clear();

    bool found = selectedId <= 0;
    for (const QJsonValue &v : states) {
        const QJsonObject obj = v.toObject();
        const int sid = obj.value(QStringLiteral("f_id")).toInt();
        if (sid <= 0) {
            continue;
        }
        QString label = obj.value(QStringLiteral("f_name")).toString().trimmed();
        if (label.isEmpty()) {
            label = QString::number(sid);
        }
        ui->cbState->addItem(label, sid);
        if (sid == selectedId) {
            found = true;
        }
    }

    if (!found && selectedId > 0) {
        ui->cbState->addItem(tr("Unknown #%1").arg(selectedId), selectedId);
    }

    if (ui->cbState->count() == 0) {
        ui->cbState->addItem(tr("Active"), 1);
    }

    const int idx = ui->cbState->findData(selectedId > 0 ? selectedId : 1);
    ui->cbState->setCurrentIndex(idx >= 0 ? idx : 0);
}

void DlgStorage::applyRow(const QJsonObject &row)
{
    mId = row.value(QStringLiteral("f_id")).toInt(mId);
    ui->leName->setText(row.value(QStringLiteral("f_name")).toString());
    fillStates(row.value(QStringLiteral("f_states")).toArray(),
               row.value(QStringLiteral("f_state")).toInt(1));
    ui->sbInputCounter->setValue(row.value(QStringLiteral("f_inputcounter")).toInt());
    ui->sbOutputCounter->setValue(row.value(QStringLiteral("f_outcounter")).toInt());
    ui->sbMoveCounter->setValue(row.value(QStringLiteral("f_movecounter")).toInt());
    ui->sbComplectCounter->setValue(row.value(QStringLiteral("f_complectcounter")).toInt());
    mHasPurchaseDebt = row.value(QStringLiteral("has_purchase_debt")).toInt() == 1;
    mPurchaseDebtCount = row.value(QStringLiteral("purchase_debt_count")).toInt();
    mPurchaseDebtSum = row.value(QStringLiteral("purchase_debt_sum")).toDouble();
    const bool canDelete = mUser && mUser->id() == 1;
    ui->btnDelete->setVisible(mId > 0 && canDelete);
}

QString DlgStorage::deleteWarningMessage(const QString &storageName, bool hasPurchaseDebt,
                                         int purchaseDebtCount, double purchaseDebtSum) const
{
    const QString name = storageName.isEmpty() ? QString::number(mId) : storageName;
    QString message = tr("The entire storage \"%1\" will be deleted, including all stock movements and documents. This cannot be undone.")
                          .arg(name);
    if (hasPurchaseDebt) {
        message += QStringLiteral("\n\n");
        message += tr("WARNING: this storage has purchases that created supplier debt (%1 docs, debt %2). Debts for these purchases will also be deleted.")
                       .arg(purchaseDebtCount)
                       .arg(float_str(purchaseDebtSum, 2));
    }
    return message;
}

void DlgStorage::confirmAndRemove(const QString &storageName, bool hasPurchaseDebt,
                                  int purchaseDebtCount, double purchaseDebtSum)
{
    if (!DlgConfirmNumber::ask(this, tr("Delete storage"),
                               deleteWarningMessage(storageName, hasPurchaseDebt,
                                                    purchaseDebtCount, purchaseDebtSum))) {
        return;
    }

    NInterface::query(QStringLiteral("/engine/v2/officen/editors/remove"),
                      mUser->mSessionKey,
                      this,
                      {{QStringLiteral("editor"), QStringLiteral("form_storages")},
                       {QStringLiteral("f_id"), mId}},
                      [this](const QJsonObject &) { accept(); },
                      [](const QJsonObject &) { return false; },
                      true);
}

void DlgStorage::loadData()
{
    NInterface::query1(QStringLiteral("/engine/v2/officen/editors/get-item"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("editor"), QStringLiteral("form_storages")},
                        {QStringLiteral("id"), mId}},
                       [this](const QJsonObject &jdoc) {
                           applyRow(jdoc.value(QStringLiteral("row")).toObject());
                       });
}

void DlgStorage::trySave()
{
    const QString name = ui->leName->text().trimmed();
    if (name.isEmpty()) {
        C5Message::error(tr("Name is required"));
        return;
    }

    const int state = ui->cbState->currentData().toInt();
    if (state <= 0) {
        C5Message::error(tr("State is required"));
        return;
    }

    NInterface::query(QStringLiteral("/engine/v2/officen/editors/save"),
                      mUser->mSessionKey,
                      this,
                      {
                          {QStringLiteral("editor"), QStringLiteral("form_storages")},
                          {QStringLiteral("f_id"), mId},
                          {QStringLiteral("f_name"), name},
                          {QStringLiteral("f_state"), state},
                          {QStringLiteral("f_inputcounter"), ui->sbInputCounter->value()},
                          {QStringLiteral("f_outcounter"), ui->sbOutputCounter->value()},
                          {QStringLiteral("f_movecounter"), ui->sbMoveCounter->value()},
                          {QStringLiteral("f_complectcounter"), ui->sbComplectCounter->value()},
                      },
                      [this](const QJsonObject &jdoc) {
                          mId = jdoc.value(QStringLiteral("f_id")).toInt(mId);
                          accept();
                      },
                      [](const QJsonObject &) { return false; },
                      true);
}

void DlgStorage::tryDelete()
{
    if (mId <= 0) {
        return;
    }
    if (!mUser || mUser->id() != 1) {
        C5Message::error(tr("Only superadmin can delete storage"));
        return;
    }

    const QString storageName = ui->leName->text().trimmed();

    // Refresh debt flag right before delete so the warning stays accurate.
    NInterface::query1(QStringLiteral("/engine/v2/officen/editors/get-item"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("editor"), QStringLiteral("form_storages")},
                        {QStringLiteral("id"), mId}},
                       [this, storageName](const QJsonObject &jdoc) {
                           const QJsonObject row = jdoc.value(QStringLiteral("row")).toObject();
                           const bool hasDebt = row.value(QStringLiteral("has_purchase_debt")).toInt() == 1;
                           const int debtCount = row.value(QStringLiteral("purchase_debt_count")).toInt();
                           const double debtSum = row.value(QStringLiteral("purchase_debt_sum")).toDouble();
                           mHasPurchaseDebt = hasDebt;
                           mPurchaseDebtCount = debtCount;
                           mPurchaseDebtSum = debtSum;
                           confirmAndRemove(storageName.isEmpty()
                                                ? row.value(QStringLiteral("f_name")).toString()
                                                : storageName,
                                            hasDebt, debtCount, debtSum);
                       });
}
