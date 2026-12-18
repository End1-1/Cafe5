#include "rstoremovesreport.h"

#include <QDate>
#include <QIcon>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QPointer>
#include <QTableView>
#include <QTimer>

#include "c5config.h"
#include "c5mainwindow.h"
#include "c5message.h"
#include "c5user.h"
#include "c5utils.h"
#include "format_date.h"
#include "ninterface.h"
#include "rfilterdialog.h"
#include "ui_rabstracteditorreport.h"

RStoreMovesReport::RStoreMovesReport(const QString &title, QIcon icon, const QString &editorName,
                                     QWidget *parent)
    : RAbstractEditorReport(title, icon, editorName, parent)
{
    // Auto-connect may bind the base slot; wire the override explicitly.
    disconnect(ui->tbl, &QTableView::doubleClicked, this, nullptr);
    connect(ui->tbl, &QTableView::doubleClicked, this, &RStoreMovesReport::on_tbl_doubleClicked);
}

void RStoreMovesReport::on_tbl_doubleClicked(const QModelIndex &index)
{
    if(viewModeValue() == kTAccountMode) {
        openTAccountDrillDown(index);
        return;
    }
    RAbstractEditorReport::on_tbl_doubleClicked(index);
}

void RStoreMovesReport::openTAccountDrillDown(const QModelIndex &viewIndex)
{
    if(!viewIndex.isValid()) {
        return;
    }
    const QModelIndex srcIndex = reportMapViewIndexToSource(viewIndex);
    if(!srcIndex.isValid()) {
        return;
    }

    const int col = srcIndex.column();
    int moveSide = 0;
    int valueCol = -1;
    if(col == kColIn || col == kColInSum) {
        moveSide = 1;
        valueCol = kColIn;
    } else if(col == kColOut || col == kColOutSum) {
        moveSide = 2;
        valueCol = kColOut;
    } else {
        return;
    }

    if(str_float(reportSourceCellData(srcIndex.row(), valueCol).toString()) == 0.0) {
        return;
    }

    const QString dateStr = reportSourceCellData(srcIndex.row(), kColDate).toString().trimmed();
    const QDate day = QDate::fromString(dateStr, FORMAT_DATE_TO_STR);
    if(!day.isValid()) {
        C5Message::error(tr("Invalid date"));
        return;
    }
    const QString dayMysql = day.toString(FORMAT_DATE_TO_STR_MYSQL);

    const int goodsId = filterObject(QStringLiteral("goods_id")).value(QStringLiteral("goods_id")).toInt();
    if(goodsId <= 0) {
        C5Message::error(tr("Select an item"));
        return;
    }
    const int storeId = filterObject(QStringLiteral("store_id")).value(QStringLiteral("store_id")).toInt();

    const QString tPrefix = QStringLiteral("%1_%2").arg(mEditorName).arg(kTAccountMode);
    const QString goodsName = __c5config.getRegValue(
                                  QStringLiteral("rfilter_%1_goods_id_name").arg(tPrefix))
                                  .toString();
    const QString storeName = __c5config.getRegValue(
                                  QStringLiteral("rfilter_%1_store_id_name").arg(tPrefix))
                                  .toString();

    QJsonArray filterValues{
        QJsonObject{{QStringLiteral("viewmode"), kMovesMode}},
        QJsonObject{{QStringLiteral("date1"), dayMysql}},
        QJsonObject{{QStringLiteral("date2"), dayMysql}},
        QJsonObject{{QStringLiteral("goods_id"), goodsId}},
        QJsonObject{{QStringLiteral("status_id"), 1}},
        QJsonObject{{QStringLiteral("move_side"), moveSide}},
    };
    if(storeId > 0) {
        filterValues.append(QJsonObject{{QStringLiteral("store_id"), storeId}});
    }

    const QString movesPrefix = QStringLiteral("%1_%2").arg(mEditorName).arg(kMovesMode);
    __c5config.setRegValue(QStringLiteral("rfilter_%1_goods_id").arg(movesPrefix), goodsId);
    __c5config.setRegValue(QStringLiteral("rfilter_%1_goods_id_name").arg(movesPrefix), goodsName);
    if(storeId > 0) {
        __c5config.setRegValue(QStringLiteral("rfilter_%1_store_id").arg(movesPrefix), storeId);
        __c5config.setRegValue(QStringLiteral("rfilter_%1_store_id_name").arg(movesPrefix), storeName);
    }

    const QString filterKey = QStringLiteral("filter_values_") + mEditorName;
    const QString modeKey = QStringLiteral("filter_values_%1_%2").arg(mEditorName).arg(kMovesMode);
    const QString prevFilter = __c5config.getRegValue(filterKey, QString()).toString();
    const QString prevModeFilter = __c5config.getRegValue(modeKey, QString()).toString();
    const QByteArray filterJson = QJsonDocument(filterValues).toJson(QJsonDocument::Compact);
    __c5config.setRegValue(filterKey, QString::fromUtf8(filterJson));
    __c5config.setRegValue(modeKey, QString::fromUtf8(filterJson));

    const QString title = (moveSide == 1) ? tr("Store input") : tr("Store output");
    auto *report = new RStoreMovesReport(title, QIcon(QStringLiteral(":/goods.png")), mEditorName);
    report->overrideFilterValues(filterValues);
    __c5config.setRegValue(filterKey, prevFilter);
    __c5config.setRegValue(modeKey, prevModeFilter);
    __mainWindow->addWidget(report);
}

void RStoreMovesReport::promptTAccountForGoods(int goodsId, const QString &goodsName, int storeId,
                                               const QString &storeName)
{
    if(goodsId <= 0) {
        return;
    }

    setDeferredLoad(true);

    const QString prefix = QStringLiteral("%1_%2").arg(mEditorName).arg(kTAccountMode);
    const QString goodsKey = QStringLiteral("rfilter_%1_goods_id").arg(prefix);
    const QString goodsNameKey = goodsKey + QStringLiteral("_name");
    const QString storeKey = QStringLiteral("rfilter_%1_store_id").arg(prefix);
    const QString storeNameKey = storeKey + QStringLiteral("_name");

    mPrevGoods = __c5config.getRegValue(goodsKey);
    mPrevGoodsName = __c5config.getRegValue(goodsNameKey);
    mPrevStore = __c5config.getRegValue(storeKey);
    mPrevStoreName = __c5config.getRegValue(storeNameKey);
    mPendingGoodsId = goodsId;
    mPendingGoodsName = goodsName;
    mPendingStoreId = storeId;
    mPendingStoreName = storeName;

    __c5config.setRegValue(goodsKey, goodsId);
    __c5config.setRegValue(goodsNameKey, goodsName);
    if(storeId > 0) {
        __c5config.setRegValue(storeKey, storeId);
        __c5config.setRegValue(storeNameKey, storeName);
    }

    QJsonArray values;
    const QString stored = __c5config.getRegValue(
                               QStringLiteral("filter_values_%1_%2").arg(mEditorName).arg(kTAccountMode))
                               .toString();
    if(!stored.isEmpty()) {
        values = QJsonDocument::fromJson(stored.toUtf8()).array();
    }
    if(!RFilterDialog::datesPinned(mEditorName)) {
        RFilterDialog::resetDatesToToday(values);
    }
    if(values.isEmpty()) {
        const QString today = QDate::currentDate().toString(FORMAT_DATE_TO_STR_MYSQL);
        values = QJsonArray{
            QJsonObject{{QStringLiteral("date1"), today}},
            QJsonObject{{QStringLiteral("date2"), today}},
        };
    }

    replaceFilterValues(values);
    setFilterValue(QStringLiteral("viewmode"), kTAccountMode);
    setFilterValue(QStringLiteral("goods_id"), goodsId);
    if(storeId > 0) {
        setFilterValue(QStringLiteral("store_id"), storeId);
    }

    QPointer<RStoreMovesReport> self(this);
    NInterface::query1(QStringLiteral("/engine/v2/officen/editors/get-all"),
                       mUser->mSessionKey,
                       this,
                       QJsonObject{
                           {QStringLiteral("editor"), mEditorName},
                           {QStringLiteral("filter"), reportFilterValues()},
                       },
                       [self](const QJsonObject &jdoc) {
                           if(!self) {
                               return;
                           }
                           const QJsonArray filterWidget = jdoc.value(QStringLiteral("filter")).toArray();
                           if(filterWidget.isEmpty()) {
                               self->restorePendingRegistry();
                               if(__mainWindow) {
                                   __mainWindow->removeTab(self);
                               }
                               return;
                           }
                           QTimer::singleShot(0, self, [self, filterWidget]() {
                               if(!self) {
                                   return;
                               }
                               self->showTAccountFilterDialog(filterWidget);
                           });
                       });
}

void RStoreMovesReport::showTAccountFilterDialog(const QJsonArray &filterWidget)
{
    const QString prefix = QStringLiteral("%1_%2").arg(mEditorName).arg(kTAccountMode);

    QJsonArray dialogFilter;
    for(const QJsonValue &v : filterWidget) {
        const QJsonObject jo = v.toObject();
        if(jo.value(QStringLiteral("type")).toString() == QStringLiteral("viewmode")) {
            continue;
        }
        dialogFilter.append(jo);
    }

    RFilterDialog df(mUser);
    QJsonArray dialogValues = reportFilterValues();
    df.buildWidget(prefix, dialogFilter, mEditorName, dialogValues);
    if(df.exec() != QDialog::Accepted) {
        restorePendingRegistry();
        if(__mainWindow) {
            __mainWindow->removeTab(this);
        }
        return;
    }

    dialogValues = df.filterValues();
    replaceFilterValues(dialogValues);
    setFilterValue(QStringLiteral("viewmode"), kTAccountMode);
    if(filterObject(QStringLiteral("goods_id")).value(QStringLiteral("goods_id")).toInt() <= 0) {
        setFilterValue(QStringLiteral("goods_id"), mPendingGoodsId);
        __c5config.setRegValue(QStringLiteral("rfilter_%1_goods_id").arg(prefix), mPendingGoodsId);
        __c5config.setRegValue(QStringLiteral("rfilter_%1_goods_id_name").arg(prefix), mPendingGoodsName);
    }
    if(mPendingStoreId > 0
        && filterObject(QStringLiteral("store_id")).value(QStringLiteral("store_id")).toInt() <= 0) {
        setFilterValue(QStringLiteral("store_id"), mPendingStoreId);
        __c5config.setRegValue(QStringLiteral("rfilter_%1_store_id").arg(prefix), mPendingStoreId);
        __c5config.setRegValue(QStringLiteral("rfilter_%1_store_id_name").arg(prefix), mPendingStoreName);
    }

    persistCurrentFilters();
    getData();
}

void RStoreMovesReport::restorePendingRegistry() const
{
    const QString prefix = QStringLiteral("%1_%2").arg(mEditorName).arg(kTAccountMode);
    __c5config.setRegValue(QStringLiteral("rfilter_%1_goods_id").arg(prefix), mPrevGoods);
    __c5config.setRegValue(QStringLiteral("rfilter_%1_goods_id_name").arg(prefix), mPrevGoodsName);
    __c5config.setRegValue(QStringLiteral("rfilter_%1_store_id").arg(prefix), mPrevStore);
    __c5config.setRegValue(QStringLiteral("rfilter_%1_store_id_name").arg(prefix), mPrevStoreName);
}
