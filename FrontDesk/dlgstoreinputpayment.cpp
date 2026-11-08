#include "dlgstoreinputpayment.h"
#include "ui_dlgstoreinputpayment.h"
#include "c5database.h"
#include "c5message.h"
#include "dict_payment_type.h"
#include "paymenttypenames.h"
#include <QCheckBox>
#include <QCoreApplication>
#include <QDialogButtonBox>
#include <QHash>
#include <QSettings>

namespace {

QHash<int, QPair<int, QString>> methodCashboxes()
{
    QHash<int, QPair<int, QString>> out;
    C5Database db;
    if (!db.exec(QStringLiteral(
            "select c.f_id as f_payment_type_id, c.f_id, c.f_name from cash_box c"))) {
        return out;
    }
    while (db.nextRow()) {
        const int paymentTypeId = db.getInt(QStringLiteral("f_payment_type_id"));
        const int cashboxId = db.getInt(QStringLiteral("f_id"));
        if (paymentTypeId > 0 && cashboxId > 0) {
            out.insert(paymentTypeId, {cashboxId, db.getString(QStringLiteral("f_name"))});
        }
    }
    return out;
}

bool resolveMethodCashbox(const QHash<int, QPair<int, QString>> &cashboxes, int paymentTypeId,
                          int fallbackId, const QString &fallbackName, int &cashboxId, QString &cashboxName)
{
    const auto it = cashboxes.constFind(paymentTypeId);
    if (it != cashboxes.cend() && it->first > 0) {
        cashboxId = it->first;
        cashboxName = it->second;
        return true;
    }
    if (fallbackId > 0) {
        cashboxId = fallbackId;
        cashboxName = fallbackName;
        return true;
    }
    cashboxId = 0;
    cashboxName.clear();
    return false;
}
QString paymentTypeTitle(int pt)
{
    return PaymentTypeNames::title(pt);
}

QString settingsPath(const QString &group)
{
    return QStringLiteral("%1\\%2").arg(QLatin1String(_APPLICATION_), group);
}

} // namespace

QString StorePaymentPreset::label() const
{
    if (isUnpaid()) {
        return QCoreApplication::translate("C5StoreInput", "Unpaid");
    }
    return paymentTypeTitle(paymentTypeId);
}

bool StorePaymentPreset::matches(const StorePaymentPreset &o) const
{
    return cashboxId == o.cashboxId
           && paymentTypeId == o.paymentTypeId
           && currencyId == o.currencyId;
}

void StorePaymentOptions::load()
{
    QSettings s(_ORGANIZATION_, settingsPath(settingsGroup));
    unpaidEnabled = s.value(QStringLiteral("unpaid"), true).toBool();
    cardEnabled = s.value(QStringLiteral("card"), false).toBool();
    bankEnabled = s.value(QStringLiteral("bank"), false).toBool();
    cardCashboxId = s.value(QStringLiteral("cardCashboxId"), 0).toInt();
    cardCashboxName = s.value(QStringLiteral("cardCashboxName")).toString();
    bankCashboxId = s.value(QStringLiteral("bankCashboxId"), 0).toInt();
    bankCashboxName = s.value(QStringLiteral("bankCashboxName")).toString();
    bank2Enabled = s.value(QStringLiteral("bank2"), false).toBool();
    bank2CashboxId = s.value(QStringLiteral("bank2CashboxId"), 0).toInt();
    bank2CashboxName = s.value(QStringLiteral("bank2CashboxName")).toString();
    bank3Enabled = s.value(QStringLiteral("bank3"), false).toBool();
    bank3CashboxId = s.value(QStringLiteral("bank3CashboxId"), 0).toInt();
    bank3CashboxName = s.value(QStringLiteral("bank3CashboxName")).toString();
    cashboxesConfigured = s.contains(QStringLiteral("cashboxIds"));
    enabledCashboxIds.clear();
    const QVariantList ids = s.value(QStringLiteral("cashboxIds")).toList();
    for (const QVariant &v : ids) {
        const int id = v.toInt();
        if (id > 0) {
            enabledCashboxIds.append(id);
        }
    }
    if (!cashboxesConfigured && s.value(QStringLiteral("cash"), true).toBool()) {
        cashboxesConfigured = false;
    } else if (!cashboxesConfigured && !s.value(QStringLiteral("cash"), true).toBool()) {
        cashboxesConfigured = true;
        enabledCashboxIds.clear();
    }
}

void StorePaymentOptions::save() const
{
    QSettings s(_ORGANIZATION_, settingsPath(settingsGroup));
    s.setValue(QStringLiteral("unpaid"), unpaidEnabled);
    s.setValue(QStringLiteral("card"), cardEnabled);
    s.setValue(QStringLiteral("bank"), bankEnabled);
    s.setValue(QStringLiteral("cardCashboxId"), cardCashboxId);
    s.setValue(QStringLiteral("cardCashboxName"), cardCashboxName);
    s.setValue(QStringLiteral("bankCashboxId"), bankCashboxId);
    s.setValue(QStringLiteral("bankCashboxName"), bankCashboxName);
    s.setValue(QStringLiteral("bank2"), bank2Enabled);
    s.setValue(QStringLiteral("bank2CashboxId"), bank2CashboxId);
    s.setValue(QStringLiteral("bank2CashboxName"), bank2CashboxName);
    s.setValue(QStringLiteral("bank3"), bank3Enabled);
    s.setValue(QStringLiteral("bank3CashboxId"), bank3CashboxId);
    s.setValue(QStringLiteral("bank3CashboxName"), bank3CashboxName);
    QVariantList ids;
    for (int id : enabledCashboxIds) {
        if (id > 0) {
            ids.append(id);
        }
    }
    s.setValue(QStringLiteral("cashboxIds"), ids);
    s.setValue(QStringLiteral("cash"), !ids.isEmpty());
}

QVector<StorePaymentPreset> StorePaymentOptions::buildPresets(const QVector<QPair<int, QString>> &cashboxes) const
{
    QVector<StorePaymentPreset> out;
    constexpr int curId = 1;
    const bool cashOn = !cashboxesConfigured || !enabledCashboxIds.isEmpty();
    int cashFallbackId = enabledCashboxIds.isEmpty() ? 0 : enabledCashboxIds.first();
    QString cashFallbackName;
    for (const auto &cb : cashboxes) {
        if (cb.first == cashFallbackId) {
            cashFallbackName = cb.second;
        }
    }
    const struct {
        bool enabled;
        int paymentTypeId;
        int fallbackId;
        QString fallbackName;
    } methods[] = {
        {cashOn, PAYMENT_TYPE_CASH, cashFallbackId, cashFallbackName},
        {cardEnabled, PAYMENT_TYPE_CARD, cardCashboxId, cardCashboxName},
        {bankEnabled, PAYMENT_TYPE_BANK, bankCashboxId, bankCashboxName},
        {bank2Enabled, PAYMENT_TYPE_BANK2, bank2CashboxId, bank2CashboxName},
        {bank3Enabled, PAYMENT_TYPE_BANK3, bank3CashboxId, bank3CashboxName},
    };
    const auto cashboxesByMethod = methodCashboxes();
    for (const auto &m : methods) {
        if (!m.enabled) {
            continue;
        }
        int cashboxId = 0;
        QString cashboxName;
        if (!resolveMethodCashbox(cashboxesByMethod, m.paymentTypeId, m.fallbackId, m.fallbackName,
                                  cashboxId, cashboxName)) {
            continue;
        }
        StorePaymentPreset p;
        p.cashboxId = cashboxId;
        p.cashboxName = cashboxName;
        p.paymentTypeId = m.paymentTypeId;
        p.paymentTypeName = paymentTypeTitle(m.paymentTypeId);
        p.currencyId = curId;
        out.append(p);
    }
    return out;
}

DlgStoreInputPayment::DlgStoreInputPayment(QWidget *parent)
    : QDialog(parent)
    , ui(new Ui::DlgStoreInputPayment)
{
    ui->setupUi(this);
    ui->chkCash->setText(paymentTypeTitle(PAYMENT_TYPE_CASH));
    ui->chkCard->setText(paymentTypeTitle(PAYMENT_TYPE_CARD));
    ui->chkBank->setText(paymentTypeTitle(PAYMENT_TYPE_BANK));
    ui->chkBank2->setText(paymentTypeTitle(PAYMENT_TYPE_BANK2));
    ui->chkBank3->setText(paymentTypeTitle(PAYMENT_TYPE_BANK3));

    connect(ui->buttonBox, &QDialogButtonBox::accepted, this, &DlgStoreInputPayment::tryAccept);
}

DlgStoreInputPayment::~DlgStoreInputPayment()
{
    delete ui;
}

void DlgStoreInputPayment::setOptions(const StorePaymentOptions &options)
{
    ui->chkUnpaid->setChecked(options.unpaidEnabled);
    ui->chkCash->setChecked(!options.cashboxesConfigured || !options.enabledCashboxIds.isEmpty());
    ui->chkCard->setChecked(options.cardEnabled);
    ui->chkBank->setChecked(options.bankEnabled);
    ui->chkBank2->setChecked(options.bank2Enabled);
    ui->chkBank3->setChecked(options.bank3Enabled);
}

StorePaymentOptions DlgStoreInputPayment::options() const
{
    StorePaymentOptions o;
    o.unpaidEnabled = ui->chkUnpaid->isChecked();
    o.cardEnabled = ui->chkCard->isChecked();
    o.bankEnabled = ui->chkBank->isChecked();
    o.bank2Enabled = ui->chkBank2->isChecked();
    o.bank3Enabled = ui->chkBank3->isChecked();
    o.cashboxesConfigured = true;
    const auto cashboxesByMethod = methodCashboxes();
    if (ui->chkCash->isChecked()) {
        int cashboxId = 0;
        QString cashboxName;
        if (resolveMethodCashbox(cashboxesByMethod, PAYMENT_TYPE_CASH, 0, QString(), cashboxId, cashboxName)) {
            o.enabledCashboxIds.append(cashboxId);
        }
    }
    auto keep = [&cashboxesByMethod](bool enabled, int paymentTypeId, int &id, QString &name) {
        id = 0;
        name.clear();
        if (!enabled) {
            return;
        }
        resolveMethodCashbox(cashboxesByMethod, paymentTypeId, 0, QString(), id, name);
    };
    keep(o.cardEnabled, PAYMENT_TYPE_CARD, o.cardCashboxId, o.cardCashboxName);
    keep(o.bankEnabled, PAYMENT_TYPE_BANK, o.bankCashboxId, o.bankCashboxName);
    keep(o.bank2Enabled, PAYMENT_TYPE_BANK2, o.bank2CashboxId, o.bank2CashboxName);
    keep(o.bank3Enabled, PAYMENT_TYPE_BANK3, o.bank3CashboxId, o.bank3CashboxName);
    return o;
}

bool DlgStoreInputPayment::configure(StorePaymentOptions &options,
                                     const QVector<QPair<int, QString>> &cashboxes,
                                     QWidget *parent,
                                     const QString &unpaidText,
                                     const QString &hintText)
{
    DlgStoreInputPayment dlg(parent);
    if (!unpaidText.isEmpty()) {
        dlg.ui->chkUnpaid->setText(unpaidText);
    }
    if (!hintText.isEmpty()) {
        dlg.ui->lbHint->setText(hintText);
    }
    Q_UNUSED(cashboxes);
    dlg.setOptions(options);
    if (dlg.exec() != QDialog::Accepted) {
        return false;
    }
    const QString group = options.settingsGroup;
    options = dlg.options();
    options.settingsGroup = group;
    options.save();
    return true;
}

void DlgStoreInputPayment::tryAccept()
{
    const struct {
        bool enabled;
        int paymentTypeId;
    } methods[] = {
        {ui->chkCash->isChecked(), PAYMENT_TYPE_CASH},
        {ui->chkCard->isChecked(), PAYMENT_TYPE_CARD},
        {ui->chkBank->isChecked(), PAYMENT_TYPE_BANK},
        {ui->chkBank2->isChecked(), PAYMENT_TYPE_BANK2},
        {ui->chkBank3->isChecked(), PAYMENT_TYPE_BANK3},
    };
    bool any = ui->chkUnpaid->isChecked();
    const auto cashboxesByMethod = methodCashboxes();
    for (const auto &m : methods) {
        if (!m.enabled) {
            continue;
        }
        any = true;
        int cashboxId = 0;
        QString cashboxName;
        if (!resolveMethodCashbox(cashboxesByMethod, m.paymentTypeId, 0, QString(), cashboxId, cashboxName)) {
            C5Message::error(tr("No cashbox for this payment method"));
            return;
        }
    }
    if (!any) {
        C5Message::error(tr("Enable at least one payment method"));
        return;
    }
    accept();
}
