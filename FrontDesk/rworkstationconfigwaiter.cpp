#include "rworkstationconfigwaiter.h"
#include "ui_rworkstationconfigwaiter.h"
#include <QGridLayout>
#include <QGroupBox>
#include <QScrollArea>
#include <QSizePolicy>

namespace {

const QStringList kSetupButtonKeys = {
    QStringLiteral("dlgface_disable_btnguests"),
    QStringLiteral("dlgface_disable_btninprogress"),
    QStringLiteral("dlgface_disable_btnmyorders"),
    QStringLiteral("dlgface_disable_btnnormalview"),
    QStringLiteral("dlgface_disable_preorders"),
    QStringLiteral("dglorder_disable_btntransfertable"),
    QStringLiteral("dlgorder_disable_btnactivate_preorder"),
    QStringLiteral("dlgorder_disable_btnanyqty"),
    QStringLiteral("dlgorder_disable_btnbackgroup"),
    QStringLiteral("dlgorder_disable_btnchangemenu"),
    QStringLiteral("dlgorder_disable_btnchangestaff"),
    QStringLiteral("dlgorder_disable_btndeliveryamount"),
    QStringLiteral("dlgorder_disable_btndiscount"),
    QStringLiteral("dlgorder_disable_btngroupselect"),
    QStringLiteral("dlgorder_disable_btnpackage"),
    QStringLiteral("dlgorder_disable_btnpart1"),
    QStringLiteral("dlgorder_disable_btnpart2"),
    QStringLiteral("dlgorder_disable_btnpart3"),
    QStringLiteral("dlgorder_disable_btnpartfavorite"),
    QStringLiteral("dlgorder_disable_btnpreorder_datetime"),
    QStringLiteral("dlgorder_disable_btnprepaid"),
    QStringLiteral("dlgorder_disable_btnreceiptlanguage"),
    QStringLiteral("dlgorder_disable_btnshowcustomerdisplay"),
    QStringLiteral("dlgorder_disable_btnshowhideremoved"),
    QStringLiteral("dlgorder_disable_btnservice"),
    QStringLiteral("dlgorder_disable_btnsit"),
    QStringLiteral("dlgorder_disable_btnstoplistmode"),
    QStringLiteral("dlgorder_disable_btntransferdishes"),
    QStringLiteral("payment_button_1"),
    QStringLiteral("payment_button_2"),
    QStringLiteral("payment_button_3"),
    QStringLiteral("payment_button_4"),
    QStringLiteral("payment_button_5"),
    QStringLiteral("payment_button_6"),
    QStringLiteral("payment_button_7"),
    QStringLiteral("payment_button_8"),
    QStringLiteral("payment_button_9"),
};

} // namespace

RWorkstationConfigWaiter::RWorkstationConfigWaiter(QWidget *parent)
    : RWorkstationConfigWidget(parent),
      ui(new Ui::RWorkstationConfigWaiter)
{
    mForm = new QWidget(this);
    ui->setupUi(mForm);
    buildSetupButtons();

    auto *scroll = new QScrollArea(this);
    scroll->setWidgetResizable(true);
    scroll->setFrameShape(QFrame::NoFrame);
    scroll->setWidget(mForm);
    scroll->setSizePolicy(QSizePolicy::Expanding, QSizePolicy::Expanding);
    addFormWidget(scroll);
    setSizePolicy(QSizePolicy::Expanding, QSizePolicy::Expanding);
    setMinimumWidth(720);
}

RWorkstationConfigWaiter::~RWorkstationConfigWaiter()
{
    delete ui;
}

void RWorkstationConfigWaiter::buildSetupButtons()
{
    auto *grid = new QGridLayout(ui->gbSetupButtons);
    grid->setContentsMargins(8, 8, 8, 8);
    int row = 0;
    int col = 0;

    for(const QString &key : kSetupButtonKeys) {
        auto *ch = new QCheckBox(key, ui->gbSetupButtons);
        ch->setToolTip(tr("Disable button when checked"));
        mSetupButtons.insert(key, ch);
        grid->addWidget(ch, row, col);
        col++;
        if(col >= 2) {
            col = 0;
            row++;
        }
    }
}

void RWorkstationConfigWaiter::applyLookups(const QJsonObject &jdoc)
{
    fillFiscalMachineCombo(ui->cbFiscalMachine, jdoc.value(QStringLiteral("fiscal_machines")).toArray());
    ui->gbCashboxes->setTitle(tr("Cashboxes"));
    QJsonArray cashboxes;
    for (const QJsonValue &v : jdoc.value(QStringLiteral("cashboxes")).toArray()) {
        QJsonObject row = v.toObject();
        const int id = row.value(QStringLiteral("f_id")).toInt();
        if (id <= 0) {
            continue;
        }
        row.insert(QStringLiteral("f_cashbox_id"), id);
        cashboxes.append(row);
    }
    mountPaymentMethods(ui->gridCashboxes, ui->gbCashboxes, cashboxes, 3);

    ui->cbCollectionCashbox->clear();
    ui->cbCollectionCashbox->addItem(tr("Not selected"), 0);
    for (const QJsonValue &v : cashboxes) {
        const QJsonObject row = v.toObject();
        const int id = row.value(QStringLiteral("f_id")).toInt();
        if (id <= 0) {
            continue;
        }
        const QString name = row.value(QStringLiteral("f_name")).toString().trimmed();
        ui->cbCollectionCashbox->addItem(name.isEmpty() ? QString::number(id) : name, id);
    }
}

void RWorkstationConfigWaiter::applyConfig(const QJsonObject &config)
{
    applyPaymentMethodChecks(config);
    const int collectionId = config.value(QStringLiteral("f_collection_cashbox_id")).toVariant().toInt();
    int collectionIndex = ui->cbCollectionCashbox->findData(collectionId);
    if (collectionIndex < 0 && collectionId > 0) {
        ui->cbCollectionCashbox->addItem(tr("Unknown (%1)").arg(collectionId), collectionId);
        collectionIndex = ui->cbCollectionCashbox->findData(collectionId);
    }
    ui->cbCollectionCashbox->setCurrentIndex(collectionIndex >= 0 ? collectionIndex : 0);
    ui->leHallId->setText(QString::number(config.value(QStringLiteral("f_default_hall_id")).toInt()));
    selectFiscalMachineCombo(ui->cbFiscalMachine, config.value(QStringLiteral("f_fiscal_machine_id")).toInt());
    ui->leStoreId->setText(QString::number(config.value(QStringLiteral("f_default_store_id")).toInt()));
    ui->leReceiptPhone->setText(config.value(QStringLiteral("receipt_phone")).toString());
    ui->lePrecheckPrinter->setText(config.value(QStringLiteral("precheck_printer")).toString());
    ui->pteReceiptPolicy->setPlainText(config.value(QStringLiteral("receipt_policy")).toString());
    ui->chReceiptNoTable->setChecked(config.value(QStringLiteral("receipt_no_table")).toBool(false));
    ui->chReceiptNoServiceHint->setChecked(config.value(QStringLiteral("receipt_no_service_hint")).toBool(false));
    ui->chReceiptNoDiscountHint->setChecked(config.value(QStringLiteral("receipt_no_discount_hint")).toBool(false));
    ui->leSearchMenuH->setText(QString::number(config.value(QStringLiteral("dlgsearchmenu_hsection_size")).toInt(240)));
    ui->leSearchMenuV->setText(QString::number(config.value(QStringLiteral("dlgsearchmenu_vsection_size")).toInt(100)));
    ui->chCostDependOnServiceAndDiscount->setChecked(config.value(u"cost_depend_on_service_and_discount").toBool(false));
    ui->leBillRoundTo->setText(QString::number(config.value(QStringLiteral("bill_round_to")).toInt(100)));
    ui->chDoNotPrintCustomerOnReceipt->setChecked(config.value(u"do_not_print_customer_on_receipt").toBool(false));
    ui->leCostumerNotification->setChecked(config.value(QStringLiteral("customer_notification")).toBool(false));
    ui->chAllowMixAllPayments->setChecked(config.value(QStringLiteral("allow_mix_all_payments")).toBool(false));
    ui->chPrintPrecheck->setChecked(config.value(QStringLiteral("print_precheck")).toBool(true));
    ui->chPrintFinalReceipt->setChecked(config.value(QStringLiteral("print_final_receipt")).toBool(true));
    ui->leRecentDishesMinutes->setText(QString::number(config.value(QStringLiteral("recent_dishes_minutes")).toInt(40)));
    ui->chNewLook->setChecked(config.value(QStringLiteral("newlook")).toBool(false));
    ui->chCreateGuestPartner->setChecked(config.value(QStringLiteral("create_guest_partner")).toBool(true));
    ui->chAskRemoveWithStoreOutput->setChecked(config.value(QStringLiteral("ask_remove_with_store_output")).toBool(true));

    const QJsonObject buttons = config.value(QStringLiteral("setup_buttons")).toObject();
    for(auto it = mSetupButtons.begin(); it != mSetupButtons.end(); ++it) {
        it.value()->setChecked(buttons.value(it.key()).toBool());
    }
}

QJsonObject RWorkstationConfigWaiter::collectConfig() const
{
    QJsonObject jo;
    jo.insert(u"cost_depend_on_service_and_discount", ui->chCostDependOnServiceAndDiscount->isChecked());
    {
        bool ok = false;
        int billRoundTo = ui->leBillRoundTo->text().trimmed().toInt(&ok);
        if (!ok || billRoundTo < 0) {
            billRoundTo = 100;
        }
        jo.insert(QStringLiteral("bill_round_to"), billRoundTo);
    }
    jo.insert(u"do_not_print_customer_on_receipt", ui->chDoNotPrintCustomerOnReceipt->isChecked());
    jo.insert(QStringLiteral("customer_notification"), ui->leCostumerNotification->isChecked());
    jo.insert(QStringLiteral("allow_mix_all_payments"), ui->chAllowMixAllPayments->isChecked());
    jo.insert(QStringLiteral("f_payment_types"), checkedPaymentTypeIds());
    jo.insert(QStringLiteral("f_collection_cashbox_id"), ui->cbCollectionCashbox->currentData().toInt());
    jo.insert(QStringLiteral("f_default_hall_id"), ui->leHallId->text().trimmed().toInt());
    jo.insert(QStringLiteral("f_fiscal_machine_id"), selectedFiscalMachineId(ui->cbFiscalMachine));
    jo.insert(QStringLiteral("f_default_store_id"), ui->leStoreId->text().trimmed().toInt());
    jo.insert(QStringLiteral("receipt_phone"), ui->leReceiptPhone->text().trimmed());
    jo.insert(QStringLiteral("precheck_printer"), ui->lePrecheckPrinter->text().trimmed());
    jo.insert(QStringLiteral("print_precheck"), ui->chPrintPrecheck->isChecked());
    jo.insert(QStringLiteral("print_final_receipt"), ui->chPrintFinalReceipt->isChecked());
    jo.insert(QStringLiteral("receipt_policy"), ui->pteReceiptPolicy->toPlainText());
    jo.insert(QStringLiteral("receipt_no_table"), ui->chReceiptNoTable->isChecked());
    jo.insert(QStringLiteral("receipt_no_service_hint"), ui->chReceiptNoServiceHint->isChecked());
    jo.insert(QStringLiteral("receipt_no_discount_hint"), ui->chReceiptNoDiscountHint->isChecked());
    jo.insert(QStringLiteral("dlgsearchmenu_hsection_size"), ui->leSearchMenuH->text().trimmed().toInt());
    jo.insert(QStringLiteral("dlgsearchmenu_vsection_size"), ui->leSearchMenuV->text().trimmed().toInt());
    int recentMinutes = ui->leRecentDishesMinutes->text().trimmed().toInt();
    if (recentMinutes <= 0) {
        recentMinutes = 40;
    }
    jo.insert(QStringLiteral("recent_dishes_minutes"), recentMinutes);
    jo.insert(QStringLiteral("newlook"), ui->chNewLook->isChecked());
    jo.insert(QStringLiteral("create_guest_partner"), ui->chCreateGuestPartner->isChecked());
    jo.insert(QStringLiteral("ask_remove_with_store_output"), ui->chAskRemoveWithStoreOutput->isChecked());

    QJsonObject buttons;
    for(auto it = mSetupButtons.begin(); it != mSetupButtons.end(); ++it) {
        buttons.insert(it.key(), it.value()->isChecked());
    }
    jo.insert(QStringLiteral("setup_buttons"), buttons);
    return jo;
}
