#pragma once

#include <QDialog>
#include <QJsonArray>
#include <QJsonObject>
#include <QString>

class C5User;

namespace Ui
{
class DlgSoldItemCogs;
}

class DlgSoldItemCogs : public QDialog
{
    Q_OBJECT

public:
    explicit DlgSoldItemCogs(C5User *user,
                             int goodsId,
                             const QString &goodsName,
                             const QString &date1,
                             const QString &date2,
                             int groupId,
                             int fiscalReceipt,
                             int viewMode = 1,
                             QWidget *parent = nullptr);
    ~DlgSoldItemCogs() override;

private slots:
    void onSalesSelectionChanged();
    void onSalesDoubleClicked(int row, int column);

private:
    void loadData();
    void fillTable(const QJsonObject &response);
    void showComponentsForRow(int row);
    void openOrder(const QString &orderId);

    Ui::DlgSoldItemCogs *ui = nullptr;
    C5User *mUser = nullptr;
    int mGoodsId = 0;
    QString mGoodsName;
    QString mDate1;
    QString mDate2;
    int mGroupId = 0;
    int mFiscalReceipt = 0;
    int mViewMode = 1;
    QJsonArray mRows;
};
