#pragma once

#include "rabstracteditorreport.h"

class RStockReport : public RAbstractEditorReport
{
    Q_OBJECT

public:
    explicit RStockReport(const QString &title, QIcon icon, const QString &editorName,
                          QWidget *parent = nullptr);

protected:
    void showEvent(QShowEvent *e) override;

private:
    void setupContextMenu();
    void showContextMenu(const QPoint &pos);
    void openSelectedTAccount();
    void openMoveToStore();

    int selectedGoodsId(QString *goodsName = nullptr) const;
    int currentStoreFilter(QString *storeName = nullptr) const;
    int selectedStoreId(QString *storeName = nullptr) const;
    double selectedQty() const;
    QString selectedUnitName() const;

    bool mContextMenuReady = false;

    static constexpr int kColGoodsId = 0;
    static constexpr int kColStoreName = 1;
    static constexpr int kColGoodsName = 3;
    static constexpr int kColQty = 6;
    static constexpr int kColUnit = 7;
    static constexpr int kColStoreId = 11;
};
