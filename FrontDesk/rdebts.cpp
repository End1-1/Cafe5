#include "rdebts.h"
#include <QAbstractProxyModel>
#include <QAction>
#include <QDate>
#include <QDialog>
#include <QJsonDocument>
#include <QJsonObject>
#include <QMenu>
#include <QPointer>
#include <QTableView>
#include <QToolBar>
#include "c5config.h"
#include "c5mainwindow.h"
#include "c5message.h"
#include "c5storeinput.h"
#include "c5storecomplectation.h"
#include "c5storemovement.h"
#include "c5storeoutput.h"
#include "c5user.h"
#include "c5utils.h"
#include "dlgdebtopening.h"
#include "dlgdebtsredeem.h"
#include "ninterface.h"
#include "struct_doc_store_input.h"
#include "ui_rabstracteditorreport.h"

RDebts::RDebts(const QString &title, QIcon icon, const QString &editorName)
    : RAbstractEditorReport(title, icon, editorName)
{
    // Auto-connect to base slot may skip the override; wire explicitly.
    disconnect(ui->tbl, &QTableView::doubleClicked, this, nullptr);
    connect(ui->tbl, &QTableView::doubleClicked, this, &RDebts::handleDebtsDoubleClick);
    ui->tbl->setContextMenuPolicy(Qt::CustomContextMenu);
    connect(ui->tbl, &QWidget::customContextMenuRequested, this, &RDebts::showDebtContextMenu);
}

void RDebts::reloadDebts()
{
    getData();
}

QToolBar *RDebts::toolBar()
{
    RAbstractEditorReport::toolBar();
    if(!mDebtRedeemActionInserted) {
        QAction *const first = fToolBar->actions().isEmpty() ? nullptr : fToolBar->actions().first();
        QAction *const a = new QAction(QIcon(QStringLiteral(":/cash.png")), tr("Redeem debt"), this);
        QObject::connect(a, &QAction::triggered, this, &RDebts::redeemDebt);
        a->setProperty("name", QStringLiteral("redeem_debt"));
        if(first) {
            fToolBar->insertAction(first, a);
        } else {
            fToolBar->addAction(a);
        }
        mDebtRedeemActionInserted = true;
    }
    if(!mDebtOpeningActionInserted) {
        QAction *redeem = nullptr;
        for(QAction *const action : fToolBar->actions()) {
            if(action->property("name").toString() == QStringLiteral("redeem_debt")) {
                redeem = action;
                break;
            }
        }
        QAction *const a = new QAction(QIcon(QStringLiteral(":/edit.png")), tr("Initial balance"), this);
        a->setToolTip(tr("Set initial debt or balance for a supplier or customer, even if they are not in the list yet."));
        QObject::connect(a, &QAction::triggered, this, &RDebts::editInitialBalance);
        a->setProperty("name", QStringLiteral("initial_balance"));
        if(redeem) {
            fToolBar->insertAction(redeem, a);
        } else if(!fToolBar->actions().isEmpty()) {
            fToolBar->insertAction(fToolBar->actions().first(), a);
        } else {
            fToolBar->addAction(a);
        }
        mDebtOpeningActionInserted = true;
    }
    return fToolBar;
}

void RDebts::on_tbl_doubleClicked(const QModelIndex &index)
{
    handleDebtsDoubleClick(index);
}

void RDebts::handleDebtsDoubleClick(const QModelIndex &index)
{
    if(!index.isValid()) {
        return;
    }
    const QModelIndex srcIndex = reportMapViewIndexToSource(index);
    if(!srcIndex.isValid()) {
        return;
    }

    const QJsonObject vm = filterObject(QStringLiteral("viewmode"));
    const int viewMode = vm.value(QStringLiteral("viewmode")).toInt(1);
    if(viewMode == 1 || viewMode == 3) {
        openPartnerMonthDetail(srcIndex, viewMode);
        return;
    }
    // Detailed modes only: columns Kind / DebtId exist there
    if(viewMode != 2 && viewMode != 4) {
        return;
    }

    const QString kind = reportSourceCellData(srcIndex.row(), 2).toString();
    const int debtId = reportSourceCellData(srcIndex.row(), 1).toInt();
    if(kind == QStringLiteral("opening") || kind == QStringLiteral("opening_entry")) {
        editOpeningBalance(reportSourceCellData(srcIndex.row(), 11).toInt(),
                           reportSourceCellData(srcIndex.row(), 4).toString());
        return;
    }
    // Purchase that created the supplier debt — open store document by UUID (col 0).
    if(kind == QStringLiteral("store")) {
        const QString docUuid = reportSourceCellData(srcIndex.row(), 0).toString().trimmed();
        if(docUuid.isEmpty()) {
            return;
        }
        openStoreDocument(docUuid);
        return;
    }
    // Sales / orders are not opened from debts yet; cash redeem only for payment rows.
    if(kind == QStringLiteral("order") || debtId <= 0) {
        return;
    }

    const int docType = (viewMode == 2) ? 1 : 2;
    const int currencyId = filterObject(QStringLiteral("currency")).value(QStringLiteral("currency")).toInt(0);
    if(currencyId <= 0) {
        C5Message::error(tr("Select currency in parameters."));
        return;
    }
    editRedeemDebt(debtId, docType, currencyId);
}

void RDebts::openStoreDocument(const QString &docUuid)
{
    QPointer<RDebts> self(this);
    NInterface::query1(QStringLiteral("/engine/v2/common/store-move/open"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("id"), docUuid}},
                       [self](const QJsonObject &jo) {
                           if(!self) {
                               return;
                           }
                           const QJsonObject docJo = jo.value(QStringLiteral("doc")).toObject();
                           const StoreInputDocument sid = JsonParser<StoreInputDocument>::fromJson(docJo);
                           switch(sid.type) {
                           case DOC_TYPE_STORE_MOVE: {
                               auto *sw = new C5StoreMovement(self->mUser, RDebts::tr("Store movement"), QIcon());
                               __mainWindow->addWidget(sw);
                               sw->setDocument(sid);
                               return;
                           }
                           case DOC_TYPE_STORE_COMPLECTATION: {
                               auto *sw = new C5StoreComplectation(self->mUser, RDebts::tr("Store complectation"), QIcon());
                               __mainWindow->addWidget(sw);
                               sw->setDocument(docJo);
                               return;
                           }
                           case DOC_TYPE_STORE_INPUT: {
                               auto *sw = new C5StoreInput(self->mUser, RDebts::tr("Store input"), QIcon());
                               __mainWindow->addWidget(sw);
                               sw->setDocument(sid);
                               return;
                           }
                           case DOC_TYPE_STORE_OUTPUT: {
                               auto *sw = new C5StoreOutput(self->mUser, RDebts::tr("Store output"), QIcon());
                               __mainWindow->addWidget(sw);
                               sw->setDocument(sid);
                               return;
                           }
                           default:
                               C5Message::error(RDebts::tr("Unsupported document type"));
                               return;
                           }
                       });
}

void RDebts::openPartnerMonthDetail(const QModelIndex &srcIndex, int viewMode)
{
    const int partnerId = reportSourceCellData(srcIndex.row(), 0).toInt();
    if(partnerId <= 0) {
        return;
    }
    const QString partnerName = reportSourceCellData(srcIndex.row(), 1).toString();
    const int detailedMode = (viewMode == 1) ? 2 : 4;
    const QDate date2 = QDate::currentDate();
    const QDate date1 = date2.addMonths(-1);

    switchToViewMode(detailedMode);
    setFilterValue(QStringLiteral("partner"), partnerId);
    setFilterValue(QStringLiteral("date1"), date1.toString(QStringLiteral("yyyy-MM-dd")));
    setFilterValue(QStringLiteral("date2"), date2.toString(QStringLiteral("yyyy-MM-dd")));

    const QString prefix = filterWidgetPrefix();
    __c5config.setRegValue(QStringLiteral("rfilter_%1_partner").arg(prefix), partnerId);
    __c5config.setRegValue(QStringLiteral("rfilter_%1_partner_name").arg(prefix), partnerName);
    __c5config.setRegValue(QStringLiteral("rfilter_%1_date1").arg(prefix), date1);
    __c5config.setRegValue(QStringLiteral("rfilter_%1_date2").arg(prefix), date2);
    persistCurrentFilters();
    checkViewModeButton(detailedMode);
    getData();
}

void RDebts::redeemDebt()
{
    openRedeemDialog(0, QString(), 0);
}

void RDebts::editInitialBalance()
{
    // Toolbar: always pick partner in the dialog (they may be absent from the report list).
    editOpeningBalance(0, QString());
}

QDate RDebts::suggestedOpeningDate() const
{
    const QString raw = filterObject(QStringLiteral("date1")).value(QStringLiteral("date1")).toString();
    const QDate start = QDate::fromString(raw, QStringLiteral("yyyy-MM-dd"));
    if(start.isValid()) {
        return start.addDays(-1);
    }
    return QDate(2000, 1, 1);
}

void RDebts::editOpeningBalance(int partnerId, const QString &partnerName)
{
    const int viewMode = filterObject(QStringLiteral("viewmode")).value(QStringLiteral("viewmode")).toInt(1);
    const int docType = (viewMode == 1 || viewMode == 2) ? 1 : 2;
    const int currencyId = filterObject(QStringLiteral("currency")).value(QStringLiteral("currency")).toInt(0);
    if(currencyId <= 0) {
        C5Message::error(tr("Select currency in parameters."));
        return;
    }

    DlgDebtOpening dlg(mUser, this, docType, currencyId, suggestedOpeningDate());
    if(partnerId > 0) {
        dlg.setPartner(partnerId, partnerName);
    }
    if(dlg.exec() == QDialog::Accepted) {
        reloadDebts();
    }
}

void RDebts::showDebtContextMenu(const QPoint &pos)
{
    const QModelIndex index = ui->tbl->indexAt(pos);
    if(!index.isValid()) {
        return;
    }
    ui->tbl->setCurrentIndex(index);

    int partnerId = 0;
    QString partnerName;
    double amount = 0;
    if(!selectedDebtPartner(&partnerId, &partnerName, &amount)) {
        return;
    }

    QMenu menu(this);
    QAction *act = menu.addAction(tr("Pay debt"));
    connect(act, &QAction::triggered, this, [this, partnerId, partnerName, amount]() {
        openRedeemDialog(partnerId, partnerName, amount);
    });
    QAction *actOpening = menu.addAction(tr("Initial balance"));
    connect(actOpening, &QAction::triggered, this, [this, partnerId, partnerName]() {
        editOpeningBalance(partnerId, partnerName);
    });
    menu.exec(ui->tbl->viewport()->mapToGlobal(pos));
}

bool RDebts::selectedDebtPartner(int *partnerId, QString *partnerName, double *amount) const
{
    const QModelIndex viewIndex = ui->tbl->currentIndex();
    if(!viewIndex.isValid()) {
        return false;
    }
    const QModelIndex srcIndex = reportMapViewIndexToSource(viewIndex);
    if(!srcIndex.isValid()) {
        return false;
    }

    const int viewMode = filterObject(QStringLiteral("viewmode")).value(QStringLiteral("viewmode")).toInt(1);
    const bool detailed = viewMode == 2 || viewMode == 4;
    const int idCol = detailed ? 11 : 0;
    const int nameCol = detailed ? 4 : 1;
    const int balanceCol = detailed ? 10 : 6;
    const int pid = reportSourceCellData(srcIndex.row(), idCol).toInt();
    if(pid <= 0) {
        return false;
    }

    const double balance = detailed
        ? partnerClosingBalance(pid, idCol, balanceCol)
        : str_money_mysql_format(reportSourceCellData(srcIndex.row(), balanceCol).toString());
    if(partnerId) {
        *partnerId = pid;
    }
    if(partnerName) {
        *partnerName = reportSourceCellData(srcIndex.row(), nameCol).toString().trimmed();
    }
    if(amount) {
        *amount = balance > 0.00001 ? balance : 0;
    }
    return true;
}

double RDebts::partnerClosingBalance(int partnerId, int partnerCol, int balanceCol) const
{
    QAbstractItemModel *model = ui->tbl->model();
    if(auto *proxy = qobject_cast<QAbstractProxyModel *>(model)) {
        model = proxy->sourceModel();
    }
    if(!model || partnerId <= 0) {
        return 0;
    }

    double balance = 0;
    for(int row = 0; row < model->rowCount(); ++row) {
        if(reportSourceCellData(row, partnerCol).toInt() != partnerId) {
            continue;
        }
        balance = str_money_mysql_format(reportSourceCellData(row, balanceCol).toString());
    }
    return balance;
}

void RDebts::openRedeemDialog(int partnerId, const QString &partnerName, double amount)
{
    const QJsonObject vm = filterObject(QStringLiteral("viewmode"));
    const int viewMode = vm.value(QStringLiteral("viewmode")).toInt(1);
    const int docType = (viewMode == 1 || viewMode == 2) ? 1 : 2;

    const int currencyId = filterObject(QStringLiteral("currency")).value(QStringLiteral("currency")).toInt(0);
    if(currencyId <= 0) {
        C5Message::error(tr("Select currency in parameters."));
        return;
    }

    DlgDebtsRedeem dlg(mUser, this, docType, currencyId);
    if(partnerId > 0) {
        dlg.setPartnerAndAmount(partnerId, partnerName, amount);
    }
    if(dlg.exec() != QDialog::Accepted) {
        return;
    }

    const int selectedPartnerId = dlg.partnerId();
    if(selectedPartnerId <= 0) {
        return;
    }

    QPointer<RDebts> self(this);
    QJsonObject params;
    params.insert(QStringLiteral("doc_type"), docType);
    params.insert(QStringLiteral("partner_id"), selectedPartnerId);
    params.insert(QStringLiteral("currency_id"), currencyId);
    params.insert(QStringLiteral("amount"), dlg.amount());
    params.insert(QStringLiteral("cashbox_id"), dlg.cashboxId());
    params.insert(QStringLiteral("payment_type_id"), dlg.paymentTypeId());
    params.insert(QStringLiteral("comment"), dlg.comment());
    params.insert(QStringLiteral("date"), dlg.redeemDateMysql());
    NInterface::query1(QStringLiteral("/engine/v2/waiter/cashbox/redeem-debt"),
                       mUser->mSessionKey,
                       this,
                       params,
                       [self](const QJsonObject &) {
                           if(self) {
                               C5Message::info(RDebts::tr("Redemption recorded."));
                               self->reloadDebts();
                           }
                       });
}

void RDebts::editRedeemDebt(int debtId, int docType, int currencyId)
{
    QPointer<RDebts> self(this);
    const QString sessionKey = mUser->mSessionKey;
    QJsonObject loadParams;
    loadParams.insert(QStringLiteral("debt_id"), debtId);
    NInterface::query1(QStringLiteral("/engine/v2/waiter/cashbox/get-redeem-debt"),
                       sessionKey,
                       this,
                       loadParams,
                       [self, docType, currencyId, sessionKey](const QJsonObject &jdoc) {
                           if(!self) {
                               return;
                           }
                           const QJsonObject redeem = jdoc.value(QStringLiteral("redeem")).toObject();
                           if(redeem.isEmpty()) {
                               C5Message::error(RDebts::tr("Not found"));
                               return;
                           }

                           DlgDebtsRedeem dlg(self->mUser, self, docType, currencyId);
                           dlg.loadRedeem(redeem);
                           if(dlg.exec() != QDialog::Accepted) {
                               return;
                           }

                           QJsonObject params;
                           params.insert(QStringLiteral("debt_id"), dlg.debtId());
                           if(dlg.deleteRequested()) {
                               NInterface::query1(QStringLiteral("/engine/v2/waiter/cashbox/delete-redeem-debt"),
                                                  sessionKey,
                                                  self,
                                                  params,
                                                  [self](const QJsonObject &) {
                                                      if(self) {
                                                          C5Message::info(RDebts::tr("Debt payment deleted."));
                                                          self->reloadDebts();
                                                      }
                                                  });
                               return;
                           }

                           params.insert(QStringLiteral("amount"), dlg.amount());
                           params.insert(QStringLiteral("payment_type_id"), dlg.paymentTypeId());
                           params.insert(QStringLiteral("comment"), dlg.comment());
                           params.insert(QStringLiteral("date"), dlg.redeemDateMysql());
                           NInterface::query1(QStringLiteral("/engine/v2/waiter/cashbox/update-redeem-debt"),
                                              sessionKey,
                                              self,
                                              params,
                                              [self](const QJsonObject &) {
                                                  if(self) {
                                                      C5Message::info(RDebts::tr("Debt payment updated."));
                                                      self->reloadDebts();
                                                  }
                                              });
                       });
}
