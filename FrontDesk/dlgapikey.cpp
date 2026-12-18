#include "dlgapikey.h"
#include "ui_dlgapikey.h"
#include "c5message.h"
#include "c5user.h"
#include "ninterface.h"
#include <QComboBox>
#include <QJsonObject>
#include <QSignalBlocker>
#include <QVariant>

DlgApiKey::DlgApiKey(C5User *user, int id, QWidget *parent)
    : QDialog(parent)
    , ui(new Ui::DlgApiKey)
    , mUser(user)
    , mId(id)
{
    ui->setupUi(this);
    ui->btnDelete->setVisible(mId > 0);
    setWindowTitle(mId > 0 ? tr("Edit API key") : tr("New API key"));

    connect(ui->buttonBox, &QDialogButtonBox::accepted, this, &DlgApiKey::trySave);
    connect(ui->buttonBox, &QDialogButtonBox::rejected, this, &QDialog::reject);
    connect(ui->btnDelete, &QPushButton::clicked, this, &DlgApiKey::tryDelete);
    connect(ui->cbPartner, QOverload<int>::of(&QComboBox::currentIndexChanged),
            this, &DlgApiKey::onPartnerChanged);

    loadData();
}

DlgApiKey::~DlgApiKey()
{
    delete ui;
}

QString DlgApiKey::currentPartner() const
{
    return ui->cbPartner->currentData().toString().trimmed().toLower();
}

void DlgApiKey::fillNamedCombo(QComboBox *combo, const QJsonArray &rows, int selectedId,
                               const QString &emptyLabel)
{
    const QSignalBlocker blocker(combo);
    combo->clear();
    combo->addItem(emptyLabel, 0);

    bool found = selectedId <= 0;
    for (const QJsonValue &v : rows) {
        const QJsonObject obj = v.toObject();
        const int id = obj.value(QStringLiteral("f_id")).toInt();
        if (id <= 0) {
            continue;
        }
        QString label = obj.value(QStringLiteral("f_label")).toString().trimmed();
        if (label.isEmpty()) {
            label = obj.value(QStringLiteral("f_name")).toString().trimmed();
        }
        if (label.isEmpty()) {
            label = QString::number(id);
        }
        combo->addItem(label, id);
        if (id == selectedId) {
            found = true;
        }
    }

    if (!found && selectedId > 0) {
        combo->addItem(tr("Unknown #%1").arg(selectedId), selectedId);
    }

    const int idx = combo->findData(selectedId);
    combo->setCurrentIndex(idx >= 0 ? idx : 0);
}

void DlgApiKey::fillPartners(const QString &selectedPartner)
{
    const QSignalBlocker blocker(ui->cbPartner);
    ui->cbPartner->clear();
    ui->cbPartner->addItem(tr("Select partner"), QString());

    const QString selected = selectedPartner.trimmed().toLower();
    bool found = selected.isEmpty();
    for (const QJsonValue &v : mPartners) {
        const QJsonObject obj = v.toObject();
        const QString partner = obj.value(QStringLiteral("f_partner")).toString().trimmed().toLower();
        if (partner.isEmpty()) {
            continue;
        }
        QString title = obj.value(QStringLiteral("f_title")).toString().trimmed();
        if (title.isEmpty()) {
            title = partner;
        }
        ui->cbPartner->addItem(QStringLiteral("%1 (%2)").arg(title, partner), partner);
        if (partner == selected) {
            found = true;
        }
    }

    if (!found && !selected.isEmpty()) {
        ui->cbPartner->addItem(tr("Unknown (%1)").arg(selected), selected);
    }

    const int idx = ui->cbPartner->findData(selected);
    ui->cbPartner->setCurrentIndex(idx >= 0 ? idx : 0);
}

void DlgApiKey::fillTables(const QJsonArray &tables, int selectedId)
{
    const QSignalBlocker blocker(ui->cbTable);
    ui->cbTable->clear();
    ui->cbTable->addItem(tr("Not bound to a table"), 0);

    bool found = selectedId <= 0;
    for (const QJsonValue &v : tables) {
        const QJsonObject obj = v.toObject();
        const int id = obj.value(QStringLiteral("f_id")).toInt();
        if (id <= 0) {
            continue;
        }
        QString label = obj.value(QStringLiteral("f_label")).toString().trimmed();
        if (label.isEmpty()) {
            const QString hall = obj.value(QStringLiteral("f_hall_name")).toString().trimmed();
            const QString name = obj.value(QStringLiteral("f_name")).toString().trimmed();
            if (!hall.isEmpty() && !name.isEmpty()) {
                label = hall + QStringLiteral(" / ") + name;
            } else if (!name.isEmpty()) {
                label = name;
            } else {
                label = QString::number(id);
            }
        }
        ui->cbTable->addItem(label, id);
        if (id == selectedId) {
            found = true;
        }
    }

    if (!found && selectedId > 0) {
        ui->cbTable->addItem(tr("Unknown table #%1").arg(selectedId), selectedId);
    }

    const int idx = ui->cbTable->findData(selectedId);
    ui->cbTable->setCurrentIndex(idx >= 0 ? idx : 0);
}

void DlgApiKey::fillCashboxes(const QJsonArray &cashboxes, const QJsonObject &row)
{
    fillNamedCombo(ui->cbCashboxCash, cashboxes,
                   row.value(QStringLiteral("f_cashbox_cash_id")).toVariant().toInt(),
                   tr("Not set"));
    fillNamedCombo(ui->cbCashboxCard, cashboxes,
                   row.value(QStringLiteral("f_cashbox_card_id")).toVariant().toInt(),
                   tr("Not set"));
    fillNamedCombo(ui->cbCashboxIdram, cashboxes,
                   row.value(QStringLiteral("f_cashbox_idram_id")).toVariant().toInt(),
                   tr("Not set"));
    fillNamedCombo(ui->cbCashboxTelcell, cashboxes,
                   row.value(QStringLiteral("f_cashbox_telcell_id")).toVariant().toInt(),
                   tr("Not set"));
}

void DlgApiKey::fillStores(const QJsonArray &stores, int selectedId)
{
    fillNamedCombo(ui->cbStore, stores, selectedId, tr("Not set"));
}

void DlgApiKey::updateWebsaleFieldsVisible()
{
    const bool websale = currentPartner() == QLatin1String("websale");
    ui->labelStore->setVisible(websale);
    ui->cbStore->setVisible(websale);
    ui->labelCashboxCash->setVisible(websale);
    ui->cbCashboxCash->setVisible(websale);
    ui->labelCashboxCard->setVisible(websale);
    ui->cbCashboxCard->setVisible(websale);
    ui->labelCashboxIdram->setVisible(websale);
    ui->cbCashboxIdram->setVisible(websale);
    ui->labelCashboxTelcell->setVisible(websale);
    ui->cbCashboxTelcell->setVisible(websale);
}

void DlgApiKey::applyPartnerMeta(const QString &partner)
{
    const QString key = partner.trimmed().toLower();
    for (const QJsonValue &v : mPartners) {
        const QJsonObject obj = v.toObject();
        if (obj.value(QStringLiteral("f_partner")).toString().compare(key, Qt::CaseInsensitive) == 0) {
            ui->leName->setText(obj.value(QStringLiteral("f_title")).toString());
            ui->lblHint->setText(obj.value(QStringLiteral("f_hint")).toString());
            updateWebsaleFieldsVisible();
            return;
        }
    }
    ui->leName->setText(key);
    ui->lblHint->clear();
    updateWebsaleFieldsVisible();
}

void DlgApiKey::applyRow(const QJsonObject &row)
{
    mId = row.value(QStringLiteral("f_id")).toInt(mId);
    ui->btnDelete->setVisible(mId > 0);
    const QString partner = row.value(QStringLiteral("f_partner")).toString();
    fillPartners(partner);
    ui->leName->setText(row.value(QStringLiteral("f_title")).toString());
    ui->leToken->setText(row.value(QStringLiteral("f_token")).toString());
    ui->cbEnabled->setChecked(row.value(QStringLiteral("f_enabled")).toVariant().toInt() != 0);
    ui->lblHint->setText(row.value(QStringLiteral("f_hint")).toString());
    const bool hasKey = row.value(QStringLiteral("f_has_key")).toVariant().toInt() != 0;
    ui->leToken->setPlaceholderText(hasKey ? tr("Leave empty to keep the current key") : QString());
    if (ui->leName->text().trimmed().isEmpty()) {
        applyPartnerMeta(partner);
    } else {
        updateWebsaleFieldsVisible();
    }
}

void DlgApiKey::loadData()
{
    NInterface::query1(QStringLiteral("/engine/v2/officen/editors/get-item"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("editor"), QStringLiteral("form_api_keys")},
                        {QStringLiteral("id"), mId}},
                       [this](const QJsonObject &jdoc) {
                           mPartners = jdoc.value(QStringLiteral("partners")).toArray();
                           const QString help = jdoc.value(QStringLiteral("help")).toString().trimmed();
                           if (!help.isEmpty()) {
                               ui->lblHelp->setText(help);
                           }
                           const QJsonObject row = jdoc.value(QStringLiteral("row")).toObject();
                           applyRow(row);
                           fillTables(jdoc.value(QStringLiteral("tables")).toArray(),
                                      row.value(QStringLiteral("f_table_id")).toVariant().toInt());
                           fillStores(jdoc.value(QStringLiteral("stores")).toArray(),
                                      row.value(QStringLiteral("f_store_id")).toVariant().toInt());
                           fillCashboxes(jdoc.value(QStringLiteral("cashboxes")).toArray(), row);
                           updateWebsaleFieldsVisible();
                       });
}

void DlgApiKey::onPartnerChanged(int)
{
    applyPartnerMeta(currentPartner());
}

void DlgApiKey::trySave()
{
    const QString partner = currentPartner();
    if (partner.isEmpty()) {
        C5Message::error(tr("Select an API partner"));
        return;
    }

    const bool websale = partner == QLatin1String("websale");
    if (websale) {
        if (ui->cbTable->currentData().toInt() <= 0) {
            C5Message::error(tr("Table is required for online sales"));
            return;
        }
        if (ui->cbStore->currentData().toInt() <= 0) {
            C5Message::error(tr("Store is required for online sales"));
            return;
        }
        if (ui->cbCashboxCash->currentData().toInt() <= 0) {
            C5Message::error(tr("Cash cashbox is required for online sales"));
            return;
        }
        if (ui->cbCashboxCard->currentData().toInt() <= 0) {
            C5Message::error(tr("Card cashbox is required for online sales"));
            return;
        }
        if (ui->cbCashboxIdram->currentData().toInt() <= 0) {
            C5Message::error(tr("Idram cashbox is required for online sales"));
            return;
        }
        if (ui->cbCashboxTelcell->currentData().toInt() <= 0) {
            C5Message::error(tr("Telcell cashbox is required for online sales"));
            return;
        }
    }

    const QString token = ui->leToken->text().trimmed();
    if (token.isEmpty() && mId <= 0) {
        C5Message::error(tr("Key is required"));
        return;
    }

    NInterface::query(QStringLiteral("/engine/v2/officen/editors/save"),
                      mUser->mSessionKey,
                      this,
                      {
                          {QStringLiteral("editor"), QStringLiteral("form_api_keys")},
                          {QStringLiteral("f_id"), mId},
                          {QStringLiteral("f_partner"), partner},
                          {QStringLiteral("f_table_id"), ui->cbTable->currentData().toInt()},
                          {QStringLiteral("f_store_id"), websale ? ui->cbStore->currentData().toInt() : 0},
                          {QStringLiteral("f_cashbox_cash_id"), websale ? ui->cbCashboxCash->currentData().toInt() : 0},
                          {QStringLiteral("f_cashbox_card_id"), websale ? ui->cbCashboxCard->currentData().toInt() : 0},
                          {QStringLiteral("f_cashbox_idram_id"), websale ? ui->cbCashboxIdram->currentData().toInt() : 0},
                          {QStringLiteral("f_cashbox_telcell_id"), websale ? ui->cbCashboxTelcell->currentData().toInt() : 0},
                          {QStringLiteral("f_token"), token},
                          {QStringLiteral("f_enabled"), ui->cbEnabled->isChecked()},
                      },
                      [this](const QJsonObject &jdoc) {
                          mId = jdoc.value(QStringLiteral("f_id")).toInt(mId);
                          accept();
                      },
                      [](const QJsonObject &) { return false; },
                      true);
}

void DlgApiKey::tryDelete()
{
    if (mId <= 0) {
        return;
    }

    if (C5Message::question(tr("Delete selected API key?")) != QDialog::Accepted) {
        return;
    }

    NInterface::query(QStringLiteral("/engine/v2/officen/editors/remove"),
                      mUser->mSessionKey,
                      this,
                      {{QStringLiteral("editor"), QStringLiteral("form_api_keys")},
                       {QStringLiteral("f_id"), mId}},
                      [this](const QJsonObject &) { accept(); },
                      [](const QJsonObject &) { return false; },
                      true);
}
