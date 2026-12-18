#pragma once

#include "rabstracteditorreport.h"

class QToolBar;

class RSoldItemsReport : public RAbstractEditorReport
{
    Q_OBJECT

public:
    explicit RSoldItemsReport(const QString &title, QIcon icon, const QString &editorName,
                              QWidget *parent = nullptr);

    QToolBar *toolBar() override;

protected:
    void showEvent(QShowEvent *e) override;
    void on_tbl_doubleClicked(const QModelIndex &index) override;

private:
    void setupContextMenu();
    void showContextMenu(const QPoint &pos);
    void openSelectedItemByOrders();
    void openSelectedItemByCogs();
    void openSelectedItemRecipe();
    void openCorrectCogs(int goodsId = 0, const QString &goodsName = QString());
    void openOrder(const QString &orderId);
    void openCheckForGoods(int goodsId, const QString &itemName);
    void showOrdersDialog(int goodsId, const QString &itemName);

    int selectedGoodsId(QString *itemName = nullptr) const;
    int currentViewMode() const;
    void currentPeriod(QString *date1, QString *date2, int *groupId, int *fiscalReceipt,
                       int *viewMode = nullptr) const;
    bool isCogsColumn(int sourceColumn) const;
    static bool isOrderId(const QString &value);
    QString columnVisibilityKey() const override;
    QString columnWidthKey() const override;

    bool mContextMenuReady = false;

    static constexpr int kCogsColumn = 10;
};
