#include "rsolditemsreport.h"

#include <QDialog>
#include <QJsonArray>
#include <QJsonObject>
#include <QMenu>
#include <QShowEvent>
#include <QToolBar>

#include "c5mainwindow.h"
#include "c5message.h"
#include "c5user.h"
#include "dlgsolditemcogs.h"
#include "dlgsolditemcorrectcogs.h"
#include "dlgsolditemorders.h"
#include "dlgsolditemrecipe.h"
#include "ninterface.h"
#include "struct_waiter_order.h"
#include "ui_rabstracteditorreport.h"
#include "worderinspector.h"

RSoldItemsReport::RSoldItemsReport(const QString &title, QIcon icon, const QString &editorName,
                                   QWidget *parent)
    : RAbstractEditorReport(title, icon, editorName, parent)
{
}

QToolBar *RSoldItemsReport::toolBar()
{
    const bool firstBuild = (fToolBar == nullptr);
    QToolBar *tb = RAbstractEditorReport::toolBar();
    if (firstBuild && tb) {
        tb->addAction(QIcon(QStringLiteral(":/goods_store.png")),
                      tr("Correct\nCOGS"),
                      this,
                      [this] { openCorrectCogs(); });
    }
    return tb;
}

void RSoldItemsReport::showEvent(QShowEvent *e)
{
    RAbstractEditorReport::showEvent(e);
    setupContextMenu();
}

void RSoldItemsReport::setupContextMenu()
{
    if (mContextMenuReady || !ui || !ui->tbl) {
        return;
    }
    mContextMenuReady = true;
    ui->tbl->setContextMenuPolicy(Qt::CustomContextMenu);
    connect(ui->tbl, &QWidget::customContextMenuRequested, this, &RSoldItemsReport::showContextMenu);
}

void RSoldItemsReport::showContextMenu(const QPoint &pos)
{
    const QModelIndex index = ui->tbl->indexAt(pos);
    if (!index.isValid()) {
        return;
    }
    ui->tbl->setCurrentIndex(index);

    QMenu menu(this);
    QAction *actOrders = menu.addAction(tr("View by orders"));
    connect(actOrders, &QAction::triggered, this, &RSoldItemsReport::openSelectedItemByOrders);
    QAction *actCogs = menu.addAction(tr("View COGS detail"));
    connect(actCogs, &QAction::triggered, this, &RSoldItemsReport::openSelectedItemByCogs);
    QAction *actRecipe = menu.addAction(tr("View recipe"));
    connect(actRecipe, &QAction::triggered, this, &RSoldItemsReport::openSelectedItemRecipe);
    QAction *actCorrect = menu.addAction(tr("Correct COGS for item"));
    connect(actCorrect, &QAction::triggered, this, [this] {
        QString itemName;
        const int goodsId = selectedGoodsId(&itemName);
        if (goodsId <= 0) {
            C5Message::error(tr("Select an item"));
            return;
        }
        openCorrectCogs(goodsId, itemName);
    });
    menu.exec(ui->tbl->viewport()->mapToGlobal(pos));
}

bool RSoldItemsReport::isOrderId(const QString &value)
{
    const QString id = value.trimmed();
    if (id.size() < 8) {
        return false;
    }
    bool numeric = false;
    id.toLongLong(&numeric);
    return !numeric;
}

int RSoldItemsReport::currentViewMode() const
{
    const int mode = viewModeValue();
    if (mode >= 0) {
        return mode;
    }
    return filterObject(QStringLiteral("viewmode")).value(QStringLiteral("viewmode")).toInt(1);
}

int RSoldItemsReport::selectedGoodsId(QString *itemName) const
{
    const QModelIndex viewIndex = ui->tbl->currentIndex();
    if (!viewIndex.isValid()) {
        return 0;
    }
    const QModelIndex srcIndex = reportMapViewIndexToSource(viewIndex);
    if (!srcIndex.isValid()) {
        return 0;
    }

    // Sold summary: col0 = goods id, name at col 6.
    // Detail, and complimentary/removed (table column after hall): name at col 7, goods id is last.
    const int summarize = filterObject(QStringLiteral("summarize")).value(QStringLiteral("summarize")).toInt(1);
    const int viewMode = currentViewMode();
    const bool placeRow = viewMode == 2 || viewMode == 3;
    int goodsCol = 0;
    if (placeRow || summarize == 0) {
        goodsCol = reportColumnFromEnd(-1);
    }
    const int goodsId = reportSourceCellData(srcIndex.row(), goodsCol).toInt();
    if (itemName) {
        *itemName = reportSourceCellData(srcIndex.row(), placeRow ? 7 : 6).toString().trimmed();
    }
    return goodsId;
}

void RSoldItemsReport::currentPeriod(QString *date1, QString *date2, int *groupId, int *fiscalReceipt,
                                     int *viewMode) const
{
    const QJsonObject d1 = filterObject(QStringLiteral("date1"));
    const QJsonObject d2 = filterObject(QStringLiteral("date2"));
    const QJsonObject gr = filterObject(QStringLiteral("group_id"));
    const QJsonObject fr = filterObject(QStringLiteral("fiscal_receipt"));
    const QJsonObject vm = filterObject(QStringLiteral("viewmode"));
    if (date1) {
        *date1 = d1.value(QStringLiteral("date1")).toString();
    }
    if (date2) {
        *date2 = d2.value(QStringLiteral("date2")).toString();
    }
    if (groupId) {
        *groupId = gr.value(QStringLiteral("group_id")).toVariant().toInt();
    }
    if (fiscalReceipt) {
        *fiscalReceipt = fr.value(QStringLiteral("fiscal_receipt")).toVariant().toInt();
    }
    if (viewMode) {
        *viewMode = vm.value(QStringLiteral("viewmode")).toInt(1);
    }
}

bool RSoldItemsReport::isCogsColumn(int sourceColumn) const
{
    return sourceColumn == kCogsColumn;
}

QString RSoldItemsReport::columnVisibilityKey() const
{
    const QString key = RAbstractEditorReport::columnVisibilityKey();
    const int mode = currentViewMode();
    if (mode == 2 || mode == 3) {
        return key + QStringLiteral("_loc");
    }
    return key;
}

QString RSoldItemsReport::columnWidthKey() const
{
    const QString key = RAbstractEditorReport::columnWidthKey();
    const int mode = currentViewMode();
    if (mode == 2 || mode == 3) {
        return key + QStringLiteral("_loc");
    }
    return key;
}

void RSoldItemsReport::showOrdersDialog(int goodsId, const QString &itemName)
{
    QString date1;
    QString date2;
    int groupId = 0;
    int fiscalReceipt = 0;
    int viewMode = 1;
    currentPeriod(&date1, &date2, &groupId, &fiscalReceipt, &viewMode);
    if (date1.isEmpty() || date2.isEmpty()) {
        C5Message::error(tr("Set the period in the filter"));
        return;
    }

    auto *dlg = new DlgSoldItemOrders(mUser, goodsId, itemName, date1, date2, groupId, fiscalReceipt, viewMode, this);
    dlg->show();
    dlg->raise();
    dlg->activateWindow();
}

void RSoldItemsReport::openOrder(const QString &orderId)
{
    const QString id = orderId.trimmed();
    if (id.isEmpty()) {
        return;
    }

    NInterface::query1(QStringLiteral("/engine/v2/waiter/order/query-order"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("id"), id}},
                       [this](const QJsonObject &jo) {
                           const QJsonObject orderJo = jo.value(QStringLiteral("order")).toObject();
                           if (orderJo.isEmpty()) {
                               C5Message::error(tr("Order not found"));
                               return;
                           }
                           WaiterOrder order = JsonParser<WaiterOrder>::fromJson(orderJo);
                           auto *sw = new WOrderInspector(mUser, tr("Order"), QIcon());
                           __mainWindow->addWidget(sw);
                           sw->setOrder(order);
                       });
}

void RSoldItemsReport::openCheckForGoods(int goodsId, const QString &itemName)
{
    if (goodsId <= 0) {
        C5Message::error(tr("Select an item"));
        return;
    }

    QString date1;
    QString date2;
    int groupId = 0;
    int fiscalReceipt = 0;
    int viewMode = 1;
    currentPeriod(&date1, &date2, &groupId, &fiscalReceipt, &viewMode);
    if (date1.isEmpty() || date2.isEmpty()) {
        C5Message::error(tr("Set the period in the filter"));
        return;
    }

    NInterface::query1(QStringLiteral("/engine/v2/officen/editors/by-orders"),
                       mUser->mSessionKey,
                       this,
                       {
                           {QStringLiteral("editor"), QStringLiteral("form_sold_items")},
                           {QStringLiteral("goods_id"), goodsId},
                           {QStringLiteral("date1"), date1},
                           {QStringLiteral("date2"), date2},
                           {QStringLiteral("group_id"), groupId},
                           {QStringLiteral("fiscal_receipt"), fiscalReceipt},
                           {QStringLiteral("viewmode"), viewMode},
                       },
                       [this, goodsId, itemName](const QJsonObject &jo) {
                           const QJsonArray rows = jo.value(QStringLiteral("rows")).toArray();
                           if (rows.size() == 1) {
                               const QJsonArray row = rows.at(0).toArray();
                               const QString orderId = row.isEmpty()
                                                           ? QString()
                                                           : row.at(0).toVariant().toString().trimmed();
                               if (!orderId.isEmpty()) {
                                   openOrder(orderId);
                                   return;
                               }
                           }
                           showOrdersDialog(goodsId, itemName);
                       });
}

void RSoldItemsReport::openSelectedItemByOrders()
{
    QString itemName;
    const int goodsId = selectedGoodsId(&itemName);
    if (goodsId <= 0) {
        C5Message::error(tr("Select an item"));
        return;
    }
    showOrdersDialog(goodsId, itemName);
}

void RSoldItemsReport::openSelectedItemByCogs()
{
    QString itemName;
    const int goodsId = selectedGoodsId(&itemName);
    if (goodsId <= 0) {
        C5Message::error(tr("Select an item"));
        return;
    }

    QString date1;
    QString date2;
    int groupId = 0;
    int fiscalReceipt = 0;
    int viewMode = 1;
    currentPeriod(&date1, &date2, &groupId, &fiscalReceipt, &viewMode);
    if (date1.isEmpty() || date2.isEmpty()) {
        C5Message::error(tr("Set the period in the filter"));
        return;
    }

    auto *dlg = new DlgSoldItemCogs(mUser, goodsId, itemName, date1, date2, groupId, fiscalReceipt, viewMode, this);
    dlg->show();
    dlg->raise();
    dlg->activateWindow();
}

void RSoldItemsReport::openSelectedItemRecipe()
{
    QString itemName;
    const int goodsId = selectedGoodsId(&itemName);
    if (goodsId <= 0) {
        C5Message::error(tr("Select an item"));
        return;
    }

    auto *dlg = new DlgSoldItemRecipe(mUser, goodsId, itemName, this);
    dlg->show();
    dlg->raise();
    dlg->activateWindow();
}

void RSoldItemsReport::openCorrectCogs(int goodsId, const QString &goodsName)
{
    QString date1;
    QString date2;
    int groupId = 0;
    int fiscalReceipt = 0;
    int viewMode = 1;
    currentPeriod(&date1, &date2, &groupId, &fiscalReceipt, &viewMode);
    if (date1.isEmpty() || date2.isEmpty()) {
        C5Message::error(tr("Set the period in the filter"));
        return;
    }

    DlgSoldItemCorrectCogs dlg(mUser, date1, date2, groupId, fiscalReceipt, viewMode, goodsId, goodsName, this);
    if (dlg.exec() == QDialog::Accepted && dlg.applied()) {
        reloadReport();
    }
}

void RSoldItemsReport::on_tbl_doubleClicked(const QModelIndex &index)
{
    if (!index.isValid()) {
        return;
    }

    ui->tbl->setCurrentIndex(index);
    const QModelIndex srcIndex = reportMapViewIndexToSource(index);
    if (!srcIndex.isValid()) {
        return;
    }

    const int viewMode = currentViewMode();
    // Complimentary (2) and removed after service print (3): open the check.
    if (viewMode == 2 || viewMode == 3) {
        const QString id = reportSourceCellData(srcIndex.row(), 0).toString().trimmed();
        if (isOrderId(id)) {
            openOrder(id);
            return;
        }
        bool goodsOk = false;
        const int goodsId = id.toInt(&goodsOk);
        const QString itemName = reportSourceCellData(srcIndex.row(), 7).toString().trimmed();
        if (!goodsOk || goodsId <= 0) {
            C5Message::error(tr("Select an item"));
            return;
        }
        // Summarized row: one check opens directly, several checks open the list.
        openCheckForGoods(goodsId, itemName);
        return;
    }

    // Double-click on COGS → breakdown of how that cost was formed.
    if (isCogsColumn(srcIndex.column())) {
        openSelectedItemByCogs();
        return;
    }

    const int summarize = filterObject(QStringLiteral("summarize")).value(QStringLiteral("summarize")).toInt(1);
    if (summarize == 1) {
        // Summarized by item → open the by-orders window for this goods.
        openSelectedItemByOrders();
        return;
    }

    // Detail mode: open the order (col0 = order id).
    openOrder(reportSourceCellData(srcIndex.row(), 0).toString());
}
