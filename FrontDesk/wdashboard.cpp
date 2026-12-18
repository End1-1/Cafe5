#include "wdashboard.h"
#include <QDialog>
#include <QJsonDocument>
#include <QJsonObject>
#include "C5StoreInput.h"
#include "c5config.h"
#include "c5mainwindow.h"
#include "c5saledoc.h"
#include "c5salefromstoreorder.h"
#include "c5storeinventory.h"
#include "c5storeoutput.h"
#include "c5storemovement.h"
#include "c5storecomplectation.h"
#include "cr5goodsgroup.h"
#include "cr5goodspartners.h"
#include "cr5goodsunit.h"
#include "cr5users.h"
#include "cr5usersgroups.h"
#include "ntablewidget.h"
#include "rabstracteditorreport.h"
#include "rcashmovement.h"
#include "rconsumedgoods.h"
#include "rsolditemsreport.h"
#include "rstockreport.h"
#include "rstoredocumentsreport.h"
#include "rstoremovesreport.h"
#include "rdebts.h"
#include "rsalary.h"
#include "rmenureport.h"
#include "rqrmenueditor.h"
#include "rorderinprogress.h"
#include "rtotalreviewreport.h"
#include "rgoodsreport.h"
#include "rworkstationsreport.h"
#include "raxrestaurantsreport.h"
#include "ui_wdashboard.h"
#include "wdashboardsettings.h"

WDashboard::WDashboard(C5User *user, QWidget *parent)
    : C5Widget(parent)
    , ui(new Ui::WDashboard)
{
    ui->setupUi(this);
    mUser = user;
    fLabel = tr("Dashboard");
    auto buttons = findChildren<QAbstractButton*>();

    for(auto *btn : std::as_const(buttons)) {
        if(btn->property("form").isValid()) {
            connect(btn, &QAbstractButton::clicked, this, &WDashboard::onCommandButtonClicked);
        }
    }

    applyButtonVisibility();
}

WDashboard::~WDashboard() { delete ui; }

QToolBar *WDashboard::toolBar()
{
    if (!fToolBar) {
        C5Widget::createToolBar();

        QWidget *spacer = new QWidget(this);
        spacer->setSizePolicy(QSizePolicy::Expanding, QSizePolicy::Preferred);
        fToolBar->addWidget(spacer);

        auto *a = fToolBar->addAction(QIcon(":/setting.png"), tr("Settings"));
        connect(a, &QAction::triggered, this, &WDashboard::openDashboardSettings);
    }

    return fToolBar;
}

void WDashboard::openDashboardSettings()
{
    const QList<QAbstractButton*> buttons = findChildren<QAbstractButton*>();
    const QString key = QStringLiteral("dashboard_buttons_visibility");
    const QString raw = __c5config.getRegValue(key, "").toString();
    const QJsonObject saved = QJsonDocument::fromJson(raw.toUtf8()).object();
    QVariantMap vm;
    for (auto it = saved.constBegin(); it != saved.constEnd(); ++it) {
        vm.insert(it.key(), it.value().toBool());
    }

    WDashboardSettings dlg(buttons, vm, this);
    if (dlg.exec() != QDialog::Accepted) {
        return;
    }

    const QVariantMap result = dlg.visibilityMap();
    QJsonObject out;
    for (auto it = result.constBegin(); it != result.constEnd(); ++it) {
        out.insert(it.key(), it.value().toBool());
    }
    __c5config.setRegValue(key, QJsonDocument(out).toJson(QJsonDocument::Compact));
    applyButtonVisibility();
}

void WDashboard::applyButtonVisibility()
{
    const QString key = QStringLiteral("dashboard_buttons_visibility");
    const QString raw = __c5config.getRegValue(key, "").toString();
    const QJsonObject vm = QJsonDocument::fromJson(raw.toUtf8()).object();
    if (vm.isEmpty()) {
        return;
    }

    const QList<QAbstractButton*> buttons = findChildren<QAbstractButton*>();
    for (QAbstractButton *btn : buttons) {
        if (!btn || !btn->property("form").isValid()) {
            continue;
        }
        const QString key = btn->objectName();
        if (vm.contains(key) && vm.value(key).isBool()) {
            btn->setVisible(vm.value(key).toBool());
        }
    }
}

void WDashboard::onCommandButtonClicked()
{
    auto *btn = qobject_cast<QAbstractButton*>(sender());

    if(!btn)
        return;

    QString form = btn->property("form").toString();
    auto *w = createForm(form, btn->icon());
    auto *dialog = qobject_cast<QDialog*>(w);

    if(dialog) {
        dialog->exec();
        return;
    }

    auto *c5widget = qobject_cast<C5Widget*>(w);

    if(c5widget) {
        __mainWindow->addWidget(c5widget);
        return;
    }
}

QWidget* WDashboard::createForm(const QString &name, QIcon icon)
{
    if (name == "form_workstations") {
        return new RWorkstationsReport(tr("Workstations"), icon, name);
    }

    if (name == "form_newsale") {
        return new C5SaleDoc(mUser, C5SaleDoc::ModeRetail);
    }

    if (name == "form_cashsessions") {
        return new RAbstractEditorReport(tr("Sales by receipts"), icon, name);
    }

    if (name == "form_newstoreinput") {
        return new C5StoreInput(mUser, tr("Store input"), icon);
    }

    if (name == "form_newstoreoutput") {
        return new C5StoreOutput(mUser, tr("Store output"), icon);
    }

    if (name == "form_newstoremovement") {
        return new C5StoreMovement(mUser, tr("Store movement"), icon);
    }

    if (name == "form_newstorecomplecation") {
        return new C5StoreComplectation(mUser, tr("Store complectation"), icon);
    }

    if (name == "form_store_documents") {
        return new RStoreDocumentsReport(tr("Store documents"), icon, name);
    }

    if (name == "form_salary") {
        return new RSalary(tr("Salary"), icon, name);
    }

    if (name == "form_store_moves") {
        return new RStoreMovesReport(tr("Store moves"), icon, name);
    }

    if (name == "form_stock") {
        return new RStockReport(tr("Stock"), icon, name);
    }

    if (name == "form_inventory") {
        auto *a = new C5StoreInventory(mUser, tr("Store inventory"), icon);
        return a;
    }

    if (name == "form_goods") {
        return new RGoodsReport(tr("Goods"), icon, name);
    }

    if (name == "form_inventory_documents") {
        return new RAbstractEditorReport(tr("Inventory"), icon, name);
    }

    if (name == "form_inventory_documents") {
        return new RAbstractEditorReport(tr("Inventory"), icon, name);
    }

    if (name == "form_sold_items") {
        return new RSoldItemsReport(tr("Sold items"), icon, name);
    }

    if (name == "form_consumed_goods") {
        return new RConsumedGoods(mUser, tr("Consumed goods"), icon);
    }

    if (name == "form_revenue") {
        return new RCashMovement(tr("Revenue"), icon, name);
    }

    if (name == "form_menu") {
        return new RMenuReport(mUser, tr("Menu"), icon);
    }

    if (name == "form_qr_menu") {
        return new RQrMenuEditor(mUser, tr("QR Menu"), icon);
    }

    if (name == "form_groups_of_goods") {
        auto *gr = new CR5GoodsGroup();
        gr->postProcess();
        return gr;
    }

    if (name == "form_goods_units") {
        auto *gu = new CR5GoodsUnit();
        gu->postProcess();
        return gu;
    }

    if (name == "form_job_title") {
        auto *jobTitles = new CR5UsersGroups();
        jobTitles->postProcess();
        return jobTitles;
    }

    if (name == "form_staff") {
        auto *users = new CR5Users();
        users->postProcess();
        return users;
    }

    if (name == "form_city_ledger") {
        auto *t = new NTableWidget(mUser, "/engine/reports/customer-debts.php");
        t->mMainWindow = __mainWindow;
        t->mHost = __c5config.dbParams().at(1);
        t->initParams({});
        t->query();
        return t;
    }

    if (name == "form_debts") {
        return new RDebts(tr("City ledger"), icon, name);
    }

    if (name == "form_partners") {
        auto *partners = new CR5GoodsPartners();
        partners->postProcess();
        return partners;
    }

    if (name == "form_summary") {
        return new RTotalReviewReport(tr("Summary"), icon, name);
    }

    if (name == "form_order_in_progress") {
        return new ROrderInProgress(tr("Order in progress"), icon, name);
    }

    if (name == "form_ax_restaurants") {
        return new RAxRestaurantsReport(tr("AX Restaurants"), icon, name);
    }

    Q_ASSERT_X(false, "check name", QString("NO WIDGET NAMED %1 ").arg(name).toLatin1());
    return nullptr;
}
