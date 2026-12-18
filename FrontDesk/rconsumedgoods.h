#pragma once

#include "c5widget.h"
#include <QJsonArray>
#include <QSet>

namespace Ui
{
class RConsumedGoods;
}

class RConsumedGoodsTree;
class RConsumedGoodsTable;

class RConsumedGoods : public C5Widget
{
    Q_OBJECT

public:
    RConsumedGoods(C5User *user, const QString &title, QIcon icon);

    ~RConsumedGoods() override;

    QToolBar *toolBar() override;

    void hotKey(const QString &key) override;

    /** Open the flat "Only consumed" tab with pre-filled filter (e.g. total-review drill-down). */
    void openOnlyConsumedWithFilter(const QJsonArray &filterValues);

protected:
    void showEvent(QShowEvent *e) override;

private slots:
    void onTabChanged(int index);

private:
    void setupTabs();
    void propagateUserToReports();
    void ensureTabLoaded(int index);
    void syncToolbarFromActiveReport();
    void recalculateStoreOutput();
    void reloadActiveReport();

    C5Widget *activeChildWidget() const;
    QJsonArray activeFilterForRecalc() const;

    bool syncQuery(const QString &route, const QJsonObject &params, QJsonObject &response, QString &error);

    Ui::RConsumedGoods *ui = nullptr;
    RConsumedGoodsTree *mTree = nullptr;
    RConsumedGoodsTable *mTable = nullptr;
    QSet<int> mLoadedTabIndexes;
    bool mRecalcActionInserted = false;
};
