#include "dlggoodsassignprop.h"
#include "ui_dlggoodsassignprop.h"
#include "c5cache.h"
#include "c5message.h"

DlgGoodsAssignProp::DlgGoodsAssignProp(int goodsCount, QWidget *parent)
    : QDialog(parent)
    , ui(new Ui::DlgGoodsAssignProp)
{
    ui->setupUi(this);
    ui->lbCount->setText(tr("Selected goods: %1").arg(goodsCount));
    ui->leGroup->setSelector(ui->leGroupName, cache_goods_group);
    ui->leUnit->setSelector(ui->leUnitName, cache_goods_unit);
    ui->leSupplier->setSelector(ui->leSupplierName, cache_goods_partners);
    setEditorsEnabled();

    connect(ui->chGroup, &QCheckBox::toggled, this, [this](bool) { setEditorsEnabled(); });
    connect(ui->chUnit, &QCheckBox::toggled, this, [this](bool) { setEditorsEnabled(); });
    connect(ui->chSupplier, &QCheckBox::toggled, this, [this](bool) { setEditorsEnabled(); });
    connect(ui->chPrice1, &QCheckBox::toggled, this, [this](bool) { setEditorsEnabled(); });
    connect(ui->chPrice2, &QCheckBox::toggled, this, [this](bool) { setEditorsEnabled(); });
    connect(ui->chPrice1disc, &QCheckBox::toggled, this, [this](bool) { setEditorsEnabled(); });
    connect(ui->chPrice2disc, &QCheckBox::toggled, this, [this](bool) { setEditorsEnabled(); });
    connect(ui->buttonBox, &QDialogButtonBox::accepted, this, &DlgGoodsAssignProp::tryAccept);
    connect(ui->buttonBox, &QDialogButtonBox::rejected, this, &QDialog::reject);
}

DlgGoodsAssignProp::~DlgGoodsAssignProp()
{
    delete ui;
}

QJsonObject DlgGoodsAssignProp::fields() const
{
    QJsonObject fields;
    if (ui->chGroup->isChecked()) {
        fields.insert(QStringLiteral("f_group"), ui->leGroup->getInteger());
    }
    if (ui->chUnit->isChecked()) {
        fields.insert(QStringLiteral("f_unit"), ui->leUnit->getInteger());
    }
    if (ui->chSupplier->isChecked()) {
        fields.insert(QStringLiteral("f_supplier"), ui->leSupplier->getInteger());
    }
    if (ui->chPrice1->isChecked()) {
        fields.insert(QStringLiteral("f_price1"), ui->lePrice1->getDouble());
    }
    if (ui->chPrice2->isChecked()) {
        fields.insert(QStringLiteral("f_price2"), ui->lePrice2->getDouble());
    }
    if (ui->chPrice1disc->isChecked()) {
        fields.insert(QStringLiteral("f_price1disc"), ui->lePrice1disc->getDouble());
    }
    if (ui->chPrice2disc->isChecked()) {
        fields.insert(QStringLiteral("f_price2disc"), ui->lePrice2disc->getDouble());
    }
    return fields;
}

void DlgGoodsAssignProp::setEditorsEnabled()
{
    ui->leGroup->setEnabled(ui->chGroup->isChecked());
    ui->leGroupName->setEnabled(ui->chGroup->isChecked());
    ui->leUnit->setEnabled(ui->chUnit->isChecked());
    ui->leUnitName->setEnabled(ui->chUnit->isChecked());
    ui->leSupplier->setEnabled(ui->chSupplier->isChecked());
    ui->leSupplierName->setEnabled(ui->chSupplier->isChecked());
    ui->lePrice1->setEnabled(ui->chPrice1->isChecked());
    ui->lePrice2->setEnabled(ui->chPrice2->isChecked());
    ui->lePrice1disc->setEnabled(ui->chPrice1disc->isChecked());
    ui->lePrice2disc->setEnabled(ui->chPrice2disc->isChecked());
}

void DlgGoodsAssignProp::tryAccept()
{
    if (ui->chGroup->isChecked() && ui->leGroup->getInteger() <= 0) {
        C5Message::error(tr("Select group"));
        return;
    }
    if (ui->chUnit->isChecked() && ui->leUnit->getInteger() <= 0) {
        C5Message::error(tr("Select unit"));
        return;
    }
    if (ui->chSupplier->isChecked() && ui->leSupplier->getInteger() <= 0) {
        C5Message::error(tr("Select partner"));
        return;
    }
    if (fields().isEmpty()) {
        C5Message::error(tr("Select at least one property"));
        return;
    }
    accept();
}
