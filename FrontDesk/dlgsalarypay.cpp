#include "dlgsalarypay.h"
#include "ui_dlgsalarypay.h"

#include "c5cache.h"
#include "c5config.h"
#include "c5message.h"
#include "c5utils.h"
#include "dict_payment_type.h"
#include "paymenttypenames.h"
#include <QDialogButtonBox>
#include <QComboBox>
#include <QFont>
#include <QPushButton>
#include <QSignalBlocker>

namespace {

const QString kDlgPayRegCashbox = QStringLiteral("salary_payment_cashbox");
const QString kDlgPayRegCashboxName = QStringLiteral("salary_payment_cashbox_name");
const QString kDlgPayRegPaymentType = QStringLiteral("salary_payment_type");

}

DlgSalaryPay::DlgSalaryPay(QWidget *parent)
    : QDialog(parent)
    , ui(new Ui::DlgSalaryPay)
{
    ui->setupUi(this);
    QFont nameFont = ui->lbEmployee->font();
    nameFont.setBold(true);
    nameFont.setPointSize(nameFont.pointSize() + 1);
    ui->lbEmployee->setFont(nameFont);

    initPayment();
    connect(ui->buttonBox, &QDialogButtonBox::accepted, this, &DlgSalaryPay::tryAccept);
    connect(ui->cbPayment, QOverload<int>::of(&QComboBox::currentIndexChanged),
            this, &DlgSalaryPay::onPaymentChanged);
    connect(ui->btnPaymentConfig, &QPushButton::clicked, this, &DlgSalaryPay::onPaymentConfigClicked);
}

DlgSalaryPay::~DlgSalaryPay()
{
    delete ui;
}

void DlgSalaryPay::setEmployee(int staffId, const QString &name, double debt)
{
    mStaffId = staffId;
    ui->lbEmployee->setText(name.trimmed());
    const QString amount = float_str(qAbs(debt), 2);
    if (debt > 0.009) {
        ui->lbDebt->setStyleSheet(QString());
        ui->lbDebt->setText(tr("We owe: %1").arg(amount));
        ui->spAmount->setDouble(debt);
    } else if (debt < -0.009) {
        ui->lbDebt->setStyleSheet(QStringLiteral("color: #b00020;"));
        ui->lbDebt->setText(tr("Employee owes us: %1").arg(amount));
        ui->spAmount->setDouble(0);
    } else {
        ui->lbDebt->setStyleSheet(QString());
        ui->lbDebt->setText(tr("No balance"));
        ui->spAmount->setDouble(0);
    }
}

int DlgSalaryPay::staffId() const
{
    return mStaffId;
}

double DlgSalaryPay::amount() const
{
    return qAbs(ui->spAmount->getDouble());
}

int DlgSalaryPay::cashboxId() const
{
    return mCurrentPayment.isUnpaid() ? 0 : mCurrentPayment.cashboxId;
}

int DlgSalaryPay::paymentTypeId() const
{
    return mCurrentPayment.isUnpaid() ? PAYMENT_TYPE_CASH : mCurrentPayment.paymentTypeId;
}

QString DlgSalaryPay::cashboxName() const
{
    return mCurrentPayment.cashboxName;
}

void DlgSalaryPay::showEvent(QShowEvent *event)
{
    QDialog::showEvent(event);
    ui->spAmount->setFocus();
    ui->spAmount->selectAll();
}

void DlgSalaryPay::tryAccept()
{
    if (amount() <= 0.009) {
        C5Message::error(tr("Enter the amount"));
        ui->spAmount->setFocus();
        return;
    }
    if (mPaymentPresets.isEmpty() && !mPaymentOptions.unpaidEnabled) {
        C5Message::error(tr("Select a cashbox"));
        return;
    }
    if (!mCurrentPayment.isUnpaid() && mCurrentPayment.cashboxId <= 0) {
        C5Message::error(tr("Select a cashbox"));
        return;
    }

    __c5config.setRegValue(kDlgPayRegCashbox, cashboxId());
    __c5config.setRegValue(kDlgPayRegCashboxName, mCurrentPayment.cashboxName);
    __c5config.setRegValue(kDlgPayRegPaymentType, paymentTypeId());
    accept();
}

void DlgSalaryPay::initPayment()
{
    mPaymentOptions.settingsGroup = QStringLiteral("SalaryPayment");
    mPaymentOptions.load();
    StorePaymentPreset preset;
    preset.cashboxId = __c5config.getRegValue(kDlgPayRegCashbox, 0).toInt();
    preset.cashboxName = __c5config.getRegValue(kDlgPayRegCashboxName).toString();
    preset.paymentTypeId = __c5config.getRegValue(kDlgPayRegPaymentType, PAYMENT_TYPE_CASH).toInt();
    if (preset.cashboxId <= 0) {
        preset = StorePaymentPreset();
    }
    selectPayment(preset);
}

QVector<QPair<int, QString>> DlgSalaryPay::loadCashboxList() const
{
    QVector<QPair<int, QString>> out;
    C5Cache *cache = C5Cache::cache(cache_cash_names);
    if (!cache) {
        return out;
    }
    for (int r = 0; r < cache->rowCount(); ++r) {
        const int id = cache->getInt(r, 0);
        if (id > 0) {
            out.append({id, cache->getString(r, 1)});
        }
    }
    return out;
}

void DlgSalaryPay::selectPayment(const StorePaymentPreset &preset)
{
    mPaymentPresets = mPaymentOptions.buildPresets(loadCashboxList());
    mCurrentPayment = StorePaymentPreset();
    if (!preset.isUnpaid()) {
        for (const StorePaymentPreset &p : mPaymentPresets) {
            if (preset.paymentTypeId > 0 && p.paymentTypeId == preset.paymentTypeId) {
                mCurrentPayment = p;
                break;
            }
        }
        if (mCurrentPayment.isUnpaid()) {
            mCurrentPayment = preset;
            mCurrentPayment.paymentTypeName = PaymentTypeNames::title(preset.paymentTypeId);
            mCurrentPayment.currencyId = 1;
            mPaymentPresets.append(mCurrentPayment);
        }
    }
    rebuildPaymentCombo();
}

void DlgSalaryPay::rebuildPaymentCombo()
{
    const QSignalBlocker blocker(ui->cbPayment);
    ui->cbPayment->clear();
    const bool showUnpaid = mPaymentOptions.unpaidEnabled;
    if (showUnpaid) {
        ui->cbPayment->addItem(tr("Not from cashbox"));
    }
    for (const StorePaymentPreset &p : mPaymentPresets) {
        ui->cbPayment->addItem(p.label());
    }

    int idx = -1;
    if (mCurrentPayment.isUnpaid()) {
        if (showUnpaid) {
            idx = 0;
        } else if (!mPaymentPresets.isEmpty()) {
            mCurrentPayment = mPaymentPresets.first();
            idx = 0;
        }
    } else {
        for (int i = 0; i < mPaymentPresets.size(); ++i) {
            if (mPaymentPresets.at(i).matches(mCurrentPayment)) {
                idx = i + (showUnpaid ? 1 : 0);
                break;
            }
        }
    }
    if (idx >= 0) {
        ui->cbPayment->setCurrentIndex(idx);
    }
}

void DlgSalaryPay::onPaymentChanged(int index)
{
    if (index < 0) {
        return;
    }
    const bool showUnpaid = mPaymentOptions.unpaidEnabled;
    if (showUnpaid && index == 0) {
        mCurrentPayment = StorePaymentPreset();
        return;
    }
    const int presetIndex = index - (showUnpaid ? 1 : 0);
    if (presetIndex >= 0 && presetIndex < mPaymentPresets.size()) {
        mCurrentPayment = mPaymentPresets.at(presetIndex);
    }
}

void DlgSalaryPay::onPaymentConfigClicked()
{
    if (!DlgStoreInputPayment::configure(mPaymentOptions,
                                         loadCashboxList(),
                                         this,
                                         tr("Not from cashbox"),
                                         tr("Enable payment methods available for salary payment"))) {
        return;
    }
    selectPayment(mCurrentPayment);
}
