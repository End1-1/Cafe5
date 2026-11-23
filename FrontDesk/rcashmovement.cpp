#include "rcashmovement.h"
#include <QAction>
#include <QDate>
#include <QDialog>
#include <QJsonObject>
#include <QMenu>
#include <QPointer>
#include <QToolBar>
#include "c5cashoperationtypes.h"
#include "c5cashtransfer.h"
#include "c5config.h"
#include "c5mainwindow.h"
#include "c5message.h"
#include "c5revenuecashop.h"
#include "c5salarypaymenteditor.h"
#include "c5storecomplectation.h"
#include "c5storeinput.h"
#include "c5storemovement.h"
#include "c5storeoutput.h"
#include "c5utils.h"
#include "dlgcashdiscrepancy.h"
#include "c5user.h"
#include "ninterface.h"
#include "struct_doc_store_input.h"
#include "struct_waiter_order.h"
#include "ui_rabstracteditorreport.h"
#include "worderinspector.h"

namespace {

constexpr int kColOpId = 0;
constexpr int kColOpType = 2;
constexpr int kColSourceId = 3;

} // namespace

RCashMovement::RCashMovement(const QString &title, QIcon icon, const QString &editorName)
    : RAbstractEditorReport(title, icon, editorName)
{
    ui->tbl->setContextMenuPolicy(Qt::CustomContextMenu);
    connect(ui->tbl, &QWidget::customContextMenuRequested, this, &RCashMovement::showCashContextMenu);
}

QToolBar* RCashMovement::toolBar()
{
    const bool firstBuild = (fToolBar == nullptr);
    QToolBar *tb = RAbstractEditorReport::toolBar();

    if(firstBuild && tb) {
        tb->addAction(QIcon(":/cash.png"), tr("Cash\nmovement"), this, [this] { openCashTransfer(); });
    }

    return tb;
}

void RCashMovement::openCashTransfer()
{
    auto *dlg = new C5CashTransfer(mUser, this);

    const QJsonObject currencyObj = filterObject(QStringLiteral("currency"));
    if(!currencyObj.isEmpty()) {
        dlg->setCurrencyId(currencyObj.value(QStringLiteral("currency")).toInt(1));
    }

    const QJsonObject cashboxObj = filterObject(QStringLiteral("cashbox"));
    if(!cashboxObj.isEmpty()) {
        const int cashboxId = cashboxObj.value(QStringLiteral("cashbox")).toInt();
        if(cashboxId > 0) {
            QString cashboxName = __c5config.getRegValue(
                QStringLiteral("rfilter_%1_cashbox_name").arg(filterWidgetPrefix())).toString();
            if(cashboxName.isEmpty()) {
                cashboxName = __c5config.getRegValue(
                    QStringLiteral("rfilter_%1_cashbox_name").arg(mEditorName)).toString();
            }
            dlg->setSourceCashbox(cashboxId,
                                  cashboxName.isEmpty() ? QString::number(cashboxId) : cashboxName);
        }
    }

    if(dlg->exec() == QDialog::Accepted) {
        getData();
    }
    dlg->deleteLater();
}

void RCashMovement::on_tbl_doubleClicked(const QModelIndex &index)
{
    const int viewMode = filterObject(QStringLiteral("viewmode")).value(QStringLiteral("viewmode")).toVariant().toInt();
    if(viewMode == 5) {
        openCashDiscrepancy(index);
        return;
    }
    if(!detailedMovement()) {
        RAbstractEditorReport::on_tbl_doubleClicked(index);
        return;
    }
    if(!index.isValid()) {
        return;
    }
    const QModelIndex srcIndex = reportMapViewIndexToSource(index);
    if(!srcIndex.isValid()) {
        return;
    }
    openCashSource(srcIndex);
}

bool RCashMovement::detailedMovement() const
{
    const QJsonObject viewModeObj = filterObject(QStringLiteral("viewmode"));
    const int viewMode = viewModeObj.value(QStringLiteral("viewmode")).toVariant().toInt();
    return viewMode == 2 || viewMode == 3;
}

void RCashMovement::showCashContextMenu(const QPoint &pos)
{
    if(!detailedMovement()) {
        return;
    }
    const QModelIndex index = ui->tbl->indexAt(pos);
    if(!index.isValid()) {
        return;
    }
    ui->tbl->setCurrentIndex(index);
    const QModelIndex srcIndex = reportMapViewIndexToSource(index);
    if(!srcIndex.isValid()) {
        return;
    }

    const int opId = reportSourceCellData(srcIndex.row(), kColOpId).toInt();
    if(opId <= 0) {
        return;
    }
    const int opType = reportSourceCellData(srcIndex.row(), kColOpType).toInt();
    const QString sourceId = reportSourceCellData(srcIndex.row(), kColSourceId).toString().trimmed();

    QString title;
    if(opType == CASH_OP_PURCHASING_COSTS && !sourceId.isEmpty()) {
        title = tr("Open purchase");
    } else if(opType == CASH_OP_SALARIES && !sourceId.isEmpty()) {
        title = tr("Open salary");
    } else if((opType == CASH_OP_SALES_REVENUE || opType == CASH_OP_DELIVERY_FEE) && !sourceId.isEmpty()) {
        title = tr("Open order");
    } else if(sourceId.isEmpty()) {
        title = tr("Open cash document");
    } else {
        return;
    }

    QMenu menu(this);
    QAction *act = menu.addAction(title);
    connect(act, &QAction::triggered, this, [this, srcIndex]() {
        openCashSource(srcIndex);
    });
    menu.exec(ui->tbl->viewport()->mapToGlobal(pos));
}

void RCashMovement::openCashSource(const QModelIndex &srcIndex)
{
    if(!srcIndex.isValid() || !detailedMovement()) {
        return;
    }
    const int opId = reportSourceCellData(srcIndex.row(), kColOpId).toInt();
    if(opId <= 0) {
        return;
    }
    const int opType = reportSourceCellData(srcIndex.row(), kColOpType).toInt();
    const QString sourceId = reportSourceCellData(srcIndex.row(), kColSourceId).toString().trimmed();

    if(opType == CASH_OP_PURCHASING_COSTS && !sourceId.isEmpty()) {
        openStoreDocument(sourceId);
        return;
    }
    if(opType == CASH_OP_SALARIES && !sourceId.isEmpty()) {
        openSalaryPayment(sourceId);
        return;
    }
    if((opType == CASH_OP_SALES_REVENUE || opType == CASH_OP_DELIVERY_FEE) && !sourceId.isEmpty()) {
        openSaleOrder(sourceId);
        return;
    }
    if(sourceId.isEmpty()) {
        openCashDocument(opId);
    }
}

void RCashMovement::openStoreDocument(const QString &id)
{
    QPointer<RCashMovement> self(this);
    NInterface::query1(QStringLiteral("/engine/v2/common/store-move/open"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("id"), id}},
                       [self](const QJsonObject &jo) {
                           if(!self) {
                               return;
                           }
                           const QJsonObject docJo = jo.value(QStringLiteral("doc")).toObject();
                           StoreInputDocument sid = JsonParser<StoreInputDocument>::fromJson(docJo);
                           switch(sid.type) {
                           case DOC_TYPE_STORE_MOVE: {
                               auto *sw = new C5StoreMovement(self->mUser, RCashMovement::tr("Store movement"), QIcon());
                               __mainWindow->addWidget(sw);
                               sw->setDocument(sid);
                               return;
                           }
                           case DOC_TYPE_STORE_COMPLECTATION: {
                               auto *sw = new C5StoreComplectation(self->mUser, RCashMovement::tr("Store complectation"), QIcon());
                               __mainWindow->addWidget(sw);
                               sw->setDocument(docJo);
                               return;
                           }
                           case DOC_TYPE_STORE_INPUT: {
                               auto *sw = new C5StoreInput(self->mUser, RCashMovement::tr("Store input"), QIcon());
                               __mainWindow->addWidget(sw);
                               sw->setDocument(sid);
                               return;
                           }
                           case DOC_TYPE_STORE_OUTPUT: {
                               auto *sw = new C5StoreOutput(self->mUser, RCashMovement::tr("Store output"), QIcon());
                               __mainWindow->addWidget(sw);
                               sw->setDocument(sid);
                               return;
                           }
                           default:
                               C5Message::error(RCashMovement::tr("Unsupported document type"));
                               return;
                           }
                       });
}

void RCashMovement::openSalaryPayment(const QString &uuid)
{
    QPointer<RCashMovement> self(this);
    NInterface::query1(QStringLiteral("/engine/v2/officen/salary/payment-date"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("uuid"), uuid}},
                       [self](const QJsonObject &jo) {
                           if(!self) {
                               return;
                           }
                           const QString dateStr = jo.value(QStringLiteral("date")).toString().left(10);
                           const QDate date = QDate::fromString(dateStr, QStringLiteral("yyyy-MM-dd"));
                           if(!date.isValid()) {
                               C5Message::error(RCashMovement::tr("Document not found"));
                               return;
                           }
                           auto *pdoc = new C5SalaryPaymentEditor();
                           pdoc->open(date);
                           __mainWindow->addWidget(pdoc);
                       });
}

void RCashMovement::openSaleOrder(const QString &id)
{
    QPointer<RCashMovement> self(this);
    NInterface::query1(QStringLiteral("/engine/v2/waiter/order/query-order"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("id"), id}},
                       [self](const QJsonObject &jo) {
                           if(!self) {
                               return;
                           }
                           const QJsonObject orderJo = jo.value(QStringLiteral("order")).toObject();
                           if(orderJo.isEmpty()) {
                               C5Message::error(RCashMovement::tr("Order not found"));
                               return;
                           }
                           WaiterOrder order = JsonParser<WaiterOrder>::fromJson(orderJo);
                           auto *sw = new WOrderInspector(self->mUser, RCashMovement::tr("Order"), QIcon());
                           __mainWindow->addWidget(sw);
                           sw->setOrder(order);
                       });
}

void RCashMovement::openCashDocument(int opId)
{
    if(opId <= 0) {
        return;
    }
    QPointer<RCashMovement> self(this);
    NInterface::query1(QStringLiteral("/engine/v2/waiter/cashbox/get-cash-operation"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("id"), opId}},
                       [self](const QJsonObject &jo) {
                           if(!self) {
                               return;
                           }
                           const QJsonObject op = jo.value(QStringLiteral("operation")).toObject();
                           if(op.isEmpty()) {
                               return;
                           }
                           auto *dlg = new C5RevenueCashOp(self->mUser, self);
                           dlg->applyOperationForEdit(op);
                           if(dlg->exec() == QDialog::Accepted) {
                               self->getData();
                           }
                           dlg->deleteLater();
                       });
}

void RCashMovement::openCashDiscrepancy(const QModelIndex &index)
{
    if(!index.isValid()) {
        return;
    }
    const QModelIndex srcIndex = reportMapViewIndexToSource(index);
    if(!srcIndex.isValid()) {
        return;
    }
    const int id = reportSourceCellData(srcIndex.row(), 0).toInt();
    if(id <= 0) {
        return;
    }
    DlgCashDiscrepancy dlg(mUser, id, this);
    if(dlg.exec() == QDialog::Accepted) {
        getData();
    }
}

void RCashMovement::newData()
{
    int cashboxId = 0;
    int currencyId = 1;
    const QJsonObject cashboxObj = filterObject("cashbox");
    if(!cashboxObj.isEmpty()) {
        cashboxId = cashboxObj.value("cashbox").toInt();
    }
    const QJsonObject currencyObj = filterObject("currency");
    if(!currencyObj.isEmpty()) {
        currencyId = currencyObj.value("currency").toInt(1);
    }

    C5RevenueCashOp d(mUser, this);
    d.setCashboxAndCurrency(cashboxId, currencyId);
    if(d.exec() == QDialog::Accepted) {
        getData();
    }
}
