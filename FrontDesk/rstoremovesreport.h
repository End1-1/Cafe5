#pragma once

#include "rabstracteditorreport.h"

#include <QVariant>

class RStoreMovesReport : public RAbstractEditorReport
{
    Q_OBJECT

public:
    explicit RStoreMovesReport(const QString &title, QIcon icon, const QString &editorName,
                               QWidget *parent = nullptr);

    /** Opens T-account mode and shows the filter with goods already selected. */
    void promptTAccountForGoods(int goodsId, const QString &goodsName, int storeId = 0,
                                const QString &storeName = QString());

protected slots:
    void on_tbl_doubleClicked(const QModelIndex &index) override;

private:
    void restorePendingRegistry() const;
    void showTAccountFilterDialog(const QJsonArray &filterWidget);
    void openTAccountDrillDown(const QModelIndex &viewIndex);

    int mPendingGoodsId = 0;
    QString mPendingGoodsName;
    int mPendingStoreId = 0;
    QString mPendingStoreName;
    QVariant mPrevGoods;
    QVariant mPrevGoodsName;
    QVariant mPrevStore;
    QVariant mPrevStoreName;

    static constexpr int kMovesMode = 1;
    static constexpr int kTAccountMode = 2;
    static constexpr int kColDate = 0;
    static constexpr int kColIn = 2;
    static constexpr int kColOut = 3;
    static constexpr int kColInSum = 6;
    static constexpr int kColOutSum = 7;
};
