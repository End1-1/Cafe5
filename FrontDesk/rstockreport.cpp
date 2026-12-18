#include "rstockreport.h"

#include <QAction>
#include <QDateTime>
#include <QIcon>
#include <QJsonObject>
#include <QMenu>
#include <QShowEvent>

#include "c5config.h"
#include "c5mainwindow.h"
#include "c5message.h"
#include "c5storemovement.h"
#include "c5utils.h"
#include "format_date.h"
#include "rstoremovesreport.h"
#include "store_document_status.h"
#include "struct_doc_store_input.h"
#include "ui_rabstracteditorreport.h"

RStockReport::RStockReport(const QString &title, QIcon icon, const QString &editorName,
                           QWidget *parent)
    : RAbstractEditorReport(title, icon, editorName, parent)
{
}

void RStockReport::showEvent(QShowEvent *e)
{
    RAbstractEditorReport::showEvent(e);
    setupContextMenu();
}

void RStockReport::setupContextMenu()
{
    if(mContextMenuReady || !ui || !ui->tbl) {
        return;
    }
    mContextMenuReady = true;
    ui->tbl->setContextMenuPolicy(Qt::CustomContextMenu);
    connect(ui->tbl, &QWidget::customContextMenuRequested, this, &RStockReport::showContextMenu);
}

void RStockReport::showContextMenu(const QPoint &pos)
{
    const QModelIndex index = ui->tbl->indexAt(pos);
    if(!index.isValid()) {
        return;
    }
    ui->tbl->setCurrentIndex(index);

    QMenu menu(this);
    QAction *actTAccount = menu.addAction(QIcon(QStringLiteral(":/report.png")), tr("Show T-account"));
    connect(actTAccount, &QAction::triggered, this, &RStockReport::openSelectedTAccount);
    QAction *actMove = menu.addAction(QIcon(QStringLiteral(":/storage.png")),
                                      tr("Move to another warehouse"));
    connect(actMove, &QAction::triggered, this, &RStockReport::openMoveToStore);
    menu.exec(ui->tbl->viewport()->mapToGlobal(pos));
}

int RStockReport::selectedGoodsId(QString *goodsName) const
{
    const QModelIndex viewIndex = ui->tbl->currentIndex();
    if(!viewIndex.isValid()) {
        return 0;
    }
    const QModelIndex srcIndex = reportMapViewIndexToSource(viewIndex);
    if(!srcIndex.isValid()) {
        return 0;
    }

    const int goodsId = reportSourceCellData(srcIndex.row(), kColGoodsId).toInt();
    if(goodsName) {
        *goodsName = reportSourceCellData(srcIndex.row(), kColGoodsName).toString().trimmed();
    }
    return goodsId;
}

int RStockReport::currentStoreFilter(QString *storeName) const
{
    const int storeId = filterObject(QStringLiteral("store")).value(QStringLiteral("store")).toInt();
    if(storeName) {
        *storeName = __c5config.getRegValue(
                         QStringLiteral("rfilter_%1_store_name").arg(filterWidgetPrefix()))
                         .toString();
    }
    return storeId;
}

int RStockReport::selectedStoreId(QString *storeName) const
{
    const QModelIndex viewIndex = ui->tbl->currentIndex();
    if(!viewIndex.isValid()) {
        return 0;
    }
    const QModelIndex srcIndex = reportMapViewIndexToSource(viewIndex);
    if(!srcIndex.isValid()) {
        return 0;
    }

    const int storeId = reportSourceCellData(srcIndex.row(), kColStoreId).toInt();
    if(storeName) {
        *storeName = reportSourceCellData(srcIndex.row(), kColStoreName).toString().trimmed();
    }
    return storeId;
}

double RStockReport::selectedQty() const
{
    const QModelIndex viewIndex = ui->tbl->currentIndex();
    if(!viewIndex.isValid()) {
        return 0;
    }
    const QModelIndex srcIndex = reportMapViewIndexToSource(viewIndex);
    if(!srcIndex.isValid()) {
        return 0;
    }
    return str_float(reportSourceCellData(srcIndex.row(), kColQty).toString());
}

QString RStockReport::selectedUnitName() const
{
    const QModelIndex viewIndex = ui->tbl->currentIndex();
    if(!viewIndex.isValid()) {
        return {};
    }
    const QModelIndex srcIndex = reportMapViewIndexToSource(viewIndex);
    if(!srcIndex.isValid()) {
        return {};
    }
    return reportSourceCellData(srcIndex.row(), kColUnit).toString().trimmed();
}

void RStockReport::openSelectedTAccount()
{
    QString goodsName;
    const int goodsId = selectedGoodsId(&goodsName);
    if(goodsId <= 0) {
        C5Message::error(tr("Select an item"));
        return;
    }

    QString storeName;
    const int storeId = currentStoreFilter(&storeName);

    auto *report = new RStoreMovesReport(tr("Store moves"), QIcon(QStringLiteral(":/goods.png")),
                                         QStringLiteral("form_store_moves"));
    report->setDeferredLoad(true);
    __mainWindow->addWidget(report);
    report->promptTAccountForGoods(goodsId, goodsName, storeId, storeName);
}

void RStockReport::openMoveToStore()
{
    QString goodsName;
    const int goodsId = selectedGoodsId(&goodsName);
    if(goodsId <= 0) {
        C5Message::error(tr("Select an item"));
        return;
    }

    QString storeName;
    const int storeId = selectedStoreId(&storeName);
    if(storeId <= 0) {
        C5Message::error(tr("Select a warehouse"));
        return;
    }

    const double qty = selectedQty();
    if(qty < 0.001) {
        C5Message::error(tr("Quantity not valid"));
        return;
    }

    StoreUser line;
    line.item_id = goodsId;
    line.item_name = goodsName;
    line.qty = qty;
    line.unit_name = selectedUnitName();
    line.price = 0;

    StoreInputDocument doc;
    doc.type = DOC_TYPE_STORE_MOVE;
    doc.status = STORE_DOC_STATUS_DRAFT;
    doc.date = QDateTime::currentDateTime().toString(FORMAT_DATETIME_TO_STR_MYSQL);
    doc.store_out = storeId;
    doc.store_out_name = storeName;
    doc.store_in = 0;
    doc.items.append(line);

    auto *sw = new C5StoreMovement(mUser, tr("Store movement"), QIcon(QStringLiteral(":/storage.png")));
    __mainWindow->addWidget(sw);
    sw->setDocument(doc);
}
