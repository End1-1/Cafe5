#include "rworkstationconfigshop.h"
#include "ui_rworkstationconfigshop.h"

#include <QJsonArray>
#include <QJsonObject>
#include <QtGlobal>

RWorkstationConfigShop::RWorkstationConfigShop(QWidget *parent)
    : RWorkstationConfigWidget(parent)
    , ui(new Ui::RWorkstationConfigShop)
{
    mForm = new QWidget(this);
    ui->setupUi(mForm);
    addFormWidget(mForm);
}

RWorkstationConfigShop::~RWorkstationConfigShop()
{
    delete ui;
}

void RWorkstationConfigShop::applyLookups(const QJsonObject &jdoc)
{
    fillFiscalMachineCombo(ui->cbFiscalMachine, jdoc.value(QStringLiteral("fiscal_machines")).toArray());
    ui->labelCashbox->setText(tr("Cashbox"));
    ui->cbCashbox->clear();
    for (const QJsonValue &v : jdoc.value(QStringLiteral("cashboxes")).toArray()) {
        const QJsonObject row = v.toObject();
        const int id = row.value(QStringLiteral("f_id")).toInt();
        if (id <= 0) {
            continue;
        }
        ui->cbCashbox->addItem(row.value(QStringLiteral("f_name")).toString(), id);
    }
}

void RWorkstationConfigShop::applyConfig(const QJsonObject &config)
{
    const int cashboxId = config.value(QStringLiteral("f_cashbox_id")).toInt();
    int cashboxIndex = ui->cbCashbox->findData(cashboxId);
    if (cashboxIndex < 0 && cashboxId > 0) {
        ui->cbCashbox->addItem(tr("Unknown (%1)").arg(cashboxId), cashboxId);
        cashboxIndex = ui->cbCashbox->findData(cashboxId);
    }
    if (cashboxIndex >= 0) {
        ui->cbCashbox->setCurrentIndex(cashboxIndex);
    }
    ui->leHallId->setText(QString::number(config.value(QStringLiteral("f_default_hall_id")).toInt()));
    selectFiscalMachineCombo(ui->cbFiscalMachine, config.value(QStringLiteral("f_fiscal_machine_id")).toInt());
    ui->leStoreId->setText(QString::number(config.value(QStringLiteral("f_default_store_id")).toInt()));
    ui->leReceiptPhone->setText(config.value(QStringLiteral("receipt_phone")).toString());
    ui->leReceiptPrinter->setText(config.value(QStringLiteral("receipt_printer")).toString());
    ui->leReceiptPrinterLeftRightMargins->setText(
        QString::number(qMax(0, config.value(QStringLiteral("f_precheck_margins")).toInt())));
    ui->chReceiptNoTable->setChecked(config.value(QStringLiteral("receipt_no_table")).toBool(false));
    ui->chReceiptNoServiceHint->setChecked(config.value(QStringLiteral("receipt_no_service_hint")).toBool(false));
    ui->chReceiptNoDiscountHint->setChecked(config.value(QStringLiteral("receipt_no_discount_hint")).toBool(false));
    ui->chAssignSaleToAssociate->setChecked(config.value(QStringLiteral("assign_sale_to_associate")).toBool(false));
    ui->leArcusPort->setText(QString::number(config.value(QStringLiteral("arcus_port")).toInt()));
    ui->leArcustAddress->setText(config.value(QStringLiteral("arcus_address")).toString());
    ui->leArcusKey->setText(config.value(QStringLiteral("arcus_key")).toString());
}

QJsonObject RWorkstationConfigShop::collectConfig() const
{
    QJsonObject jo;
    jo.insert(QStringLiteral("f_cashbox_id"), ui->cbCashbox->currentData().toInt());
    jo.insert(QStringLiteral("f_default_hall_id"), ui->leHallId->text().trimmed().toInt());
    jo.insert(QStringLiteral("f_fiscal_machine_id"), selectedFiscalMachineId(ui->cbFiscalMachine));
    jo.insert(QStringLiteral("f_default_store_id"), ui->leStoreId->text().trimmed().toInt());
    jo.insert(QStringLiteral("receipt_phone"), ui->leReceiptPhone->text().trimmed());
    jo.insert(QStringLiteral("receipt_printer"), ui->leReceiptPrinter->text().trimmed());
    jo.insert(QStringLiteral("f_precheck_margins"),
              qMax(0, ui->leReceiptPrinterLeftRightMargins->text().trimmed().toInt()));
    jo.insert(QStringLiteral("receipt_no_table"), ui->chReceiptNoTable->isChecked());
    jo.insert(QStringLiteral("receipt_no_service_hint"), ui->chReceiptNoServiceHint->isChecked());
    jo.insert(QStringLiteral("receipt_no_discount_hint"), ui->chReceiptNoDiscountHint->isChecked());
    jo.insert(QStringLiteral("assign_sale_to_associate"), ui->chAssignSaleToAssociate->isChecked());
    jo.insert(QStringLiteral("arcus_port"), ui->leArcusPort->text().trimmed().toInt());
    jo.insert(QStringLiteral("arcus_address"), ui->leArcustAddress->text().trimmed());
    jo.insert(QStringLiteral("arcus_key"), ui->leArcusKey->text().trimmed());
    return jo;
}
