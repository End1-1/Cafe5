#include "dlgsolditemcogs.h"
#include "ui_dlgsolditemcogs.h"

#include <QHeaderView>
#include <QItemSelectionModel>
#include <QJsonArray>
#include <QJsonObject>
#include <QTableWidgetItem>

#include "c5mainwindow.h"
#include "c5message.h"
#include "c5user.h"
#include "ninterface.h"
#include "struct_waiter_order.h"
#include "worderinspector.h"

namespace {

QTableWidgetItem *makeCogsItem(const QString &text, Qt::Alignment align = Qt::AlignLeft | Qt::AlignVCenter)
{
    auto *item = new QTableWidgetItem(text);
    item->setFlags(item->flags() & ~Qt::ItemIsEditable);
    item->setTextAlignment(align);
    return item;
}

} // namespace

DlgSoldItemCogs::DlgSoldItemCogs(C5User *user,
                                 int goodsId,
                                 const QString &goodsName,
                                 const QString &date1,
                                 const QString &date2,
                                 int groupId,
                                 int fiscalReceipt,
                                 int viewMode,
                                 QWidget *parent)
    : QDialog(parent)
    , ui(new Ui::DlgSoldItemCogs)
    , mUser(user)
    , mGoodsId(goodsId)
    , mGoodsName(goodsName)
    , mDate1(date1)
    , mDate2(date2)
    , mGroupId(groupId)
    , mFiscalReceipt(fiscalReceipt)
    , mViewMode(viewMode > 0 ? viewMode : 1)
{
    ui->setupUi(this);
    setWindowTitle(tr("COGS detail") + QStringLiteral(": ") + mGoodsName);
    setWindowModality(Qt::NonModal);
    setAttribute(Qt::WA_DeleteOnClose);

    ui->tblSales->setColumnHidden(0, true);
    ui->tblSales->setColumnHidden(1, true);
    ui->tblSales->horizontalHeader()->setSectionResizeMode(2, QHeaderView::ResizeToContents);
    ui->tblSales->horizontalHeader()->setSectionResizeMode(3, QHeaderView::ResizeToContents);
    ui->tblSales->horizontalHeader()->setSectionResizeMode(4, QHeaderView::Stretch);
    ui->tblSales->horizontalHeader()->setSectionResizeMode(5, QHeaderView::ResizeToContents);
    ui->tblSales->horizontalHeader()->setSectionResizeMode(6, QHeaderView::ResizeToContents);
    ui->tblSales->horizontalHeader()->setSectionResizeMode(7, QHeaderView::ResizeToContents);
    ui->tblSales->horizontalHeader()->setSectionResizeMode(8, QHeaderView::ResizeToContents);
    ui->tblSales->horizontalHeader()->setSectionResizeMode(9, QHeaderView::ResizeToContents);
    ui->tblSales->horizontalHeader()->setSectionResizeMode(10, QHeaderView::ResizeToContents);

    ui->tblComponents->horizontalHeader()->setSectionResizeMode(0, QHeaderView::Stretch);
    ui->tblComponents->horizontalHeader()->setSectionResizeMode(1, QHeaderView::ResizeToContents);
    ui->tblComponents->horizontalHeader()->setSectionResizeMode(2, QHeaderView::ResizeToContents);
    ui->tblComponents->horizontalHeader()->setSectionResizeMode(3, QHeaderView::ResizeToContents);
    ui->tblComponents->horizontalHeader()->setSectionResizeMode(4, QHeaderView::ResizeToContents);

    connect(ui->buttonBox, &QDialogButtonBox::rejected, this, &QDialog::reject);
    connect(ui->tblSales, &QTableWidget::itemSelectionChanged, this, &DlgSoldItemCogs::onSalesSelectionChanged);
    connect(ui->tblSales, &QTableWidget::cellDoubleClicked, this, &DlgSoldItemCogs::onSalesDoubleClicked);

    loadData();
}

DlgSoldItemCogs::~DlgSoldItemCogs()
{
    delete ui;
}

void DlgSoldItemCogs::loadData()
{
    ui->lbHeader->setText(tr("Loading..."));
    ui->lbSummary->clear();
    ui->tblSales->setRowCount(0);
    ui->tblComponents->setRowCount(0);
    mRows = QJsonArray();

    NInterface::query1(QStringLiteral("/engine/v2/officen/editors/by-cogs"),
                       mUser->mSessionKey,
                       this,
                       {
                           {QStringLiteral("editor"), QStringLiteral("form_sold_items")},
                           {QStringLiteral("goods_id"), mGoodsId},
                           {QStringLiteral("date1"), mDate1},
                           {QStringLiteral("date2"), mDate2},
                           {QStringLiteral("group_id"), mGroupId},
                           {QStringLiteral("fiscal_receipt"), mFiscalReceipt},
                           {QStringLiteral("viewmode"), mViewMode},
                       },
                       [this](const QJsonObject &jo) { fillTable(jo); });
}

void DlgSoldItemCogs::fillTable(const QJsonObject &response)
{
    const QString title = response.value(QStringLiteral("title")).toString();
    if (!title.isEmpty()) {
        setWindowTitle(title);
    }

    const QString name = response.value(QStringLiteral("goods_name")).toString(mGoodsName);
    const QString d1 = response.value(QStringLiteral("date1")).toString(mDate1);
    const QString d2 = response.value(QStringLiteral("date2")).toString(mDate2);
    const QString catalogCost = response.value(QStringLiteral("catalog_cost")).toString();
    ui->lbHeader->setText(tr("%1 — %2 … %3").arg(name, d1, d2));
    ui->lbSummary->setText(tr("Qty: %1, sales: %2, COGS: %3. Catalog cost now: %4")
                               .arg(response.value(QStringLiteral("sum_qty")).toString(),
                                    response.value(QStringLiteral("sum_total")).toString(),
                                    response.value(QStringLiteral("sum_cogs")).toString(),
                                    catalogCost));

    mRows = response.value(QStringLiteral("rows")).toArray();
    ui->tblSales->setRowCount(mRows.size());
    for (int r = 0; r < mRows.size(); ++r) {
        const QJsonObject row = mRows.at(r).toObject();
        ui->tblSales->setItem(r, 0, makeCogsItem(row.value(QStringLiteral("f_row_id")).toString()));
        ui->tblSales->setItem(r, 1, makeCogsItem(row.value(QStringLiteral("f_order_id")).toString()));
        ui->tblSales->setItem(r, 2, makeCogsItem(row.value(QStringLiteral("f_datecash")).toString()));
        ui->tblSales->setItem(r, 3, makeCogsItem(row.value(QStringLiteral("f_prefix")).toString()));
        ui->tblSales->setItem(r, 4, makeCogsItem(row.value(QStringLiteral("f_hall_name")).toString()));
        ui->tblSales->setItem(r, 5, makeCogsItem(row.value(QStringLiteral("f_table_name")).toString()));
        ui->tblSales->setItem(r, 6, makeCogsItem(row.value(QStringLiteral("f_qty")).toString(),
                                             Qt::AlignRight | Qt::AlignVCenter));
        ui->tblSales->setItem(r, 7, makeCogsItem(row.value(QStringLiteral("f_price")).toString(),
                                             Qt::AlignRight | Qt::AlignVCenter));
        ui->tblSales->setItem(r, 8, makeCogsItem(row.value(QStringLiteral("f_total")).toString(),
                                             Qt::AlignRight | Qt::AlignVCenter));
        ui->tblSales->setItem(r, 9, makeCogsItem(row.value(QStringLiteral("f_cogs_unit")).toString(),
                                             Qt::AlignRight | Qt::AlignVCenter));
        ui->tblSales->setItem(r, 10, makeCogsItem(row.value(QStringLiteral("f_cogs")).toString(),
                                              Qt::AlignRight | Qt::AlignVCenter));
    }

    if (mRows.isEmpty()) {
        ui->lbHeader->setText(tr("No sales found for %1 in %2 … %3").arg(name, d1, d2));
        ui->lbSummary->clear();
        return;
    }

    ui->tblSales->selectRow(0);
    showComponentsForRow(0);
}

void DlgSoldItemCogs::onSalesSelectionChanged()
{
    const auto selected = ui->tblSales->selectionModel()->selectedRows();
    if (selected.isEmpty()) {
        ui->tblComponents->setRowCount(0);
        return;
    }
    showComponentsForRow(selected.first().row());
}

void DlgSoldItemCogs::showComponentsForRow(int row)
{
    ui->tblComponents->setRowCount(0);
    if (row < 0 || row >= mRows.size()) {
        return;
    }

    const QJsonObject sale = mRows.at(row).toObject();
    const QString prefix = sale.value(QStringLiteral("f_prefix")).toString();
    const QString date = sale.value(QStringLiteral("f_datecash")).toString();
    ui->lbComponents->setText(tr("Components of sale %1 (%2) — prices at sale time")
                                  .arg(prefix, date));

    const QJsonArray components = sale.value(QStringLiteral("components")).toArray();
    ui->tblComponents->setRowCount(components.size());
    for (int i = 0; i < components.size(); ++i) {
        const QJsonObject c = components.at(i).toObject();
        ui->tblComponents->setItem(i, 0, makeCogsItem(c.value(QStringLiteral("f_name")).toString()));
        ui->tblComponents->setItem(i, 1, makeCogsItem(c.value(QStringLiteral("f_unit")).toString()));
        ui->tblComponents->setItem(i, 2, makeCogsItem(c.value(QStringLiteral("f_qty")).toString(),
                                                  Qt::AlignRight | Qt::AlignVCenter));
        ui->tblComponents->setItem(i, 3, makeCogsItem(c.value(QStringLiteral("f_price")).toString(),
                                                  Qt::AlignRight | Qt::AlignVCenter));
        ui->tblComponents->setItem(i, 4, makeCogsItem(c.value(QStringLiteral("f_total")).toString(),
                                                  Qt::AlignRight | Qt::AlignVCenter));
    }

    if (components.isEmpty()) {
        ui->lbComponents->setText(tr("No store write-off components for this sale line"));
    }
}

void DlgSoldItemCogs::onSalesDoubleClicked(int row, int column)
{
    Q_UNUSED(column);
    if (row < 0) {
        return;
    }
    QTableWidgetItem *idItem = ui->tblSales->item(row, 1);
    if (!idItem) {
        return;
    }
    const QString orderId = idItem->text().trimmed();
    if (orderId.isEmpty()) {
        return;
    }
    openOrder(orderId);
}

void DlgSoldItemCogs::openOrder(const QString &orderId)
{
    NInterface::query1(QStringLiteral("/engine/v2/waiter/order/query-order"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("id"), orderId}},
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
