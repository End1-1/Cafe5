#ifndef RDEBTS_H
#define RDEBTS_H

#include "rabstracteditorreport.h"

class QToolBar;

class RDebts : public RAbstractEditorReport
{
    Q_OBJECT
public:
    RDebts(const QString &title, QIcon icon, const QString &editorName);

    QToolBar *toolBar() override;

    void reloadDebts();

protected slots:
    void on_tbl_doubleClicked(const QModelIndex &index) override;

private:
    void redeemDebt();
    void openRedeemDialog(int partnerId, const QString &partnerName, double amount);
    void editRedeemDebt(int debtId, int docType, int currencyId);
    void handleDebtsDoubleClick(const QModelIndex &index);
    void openPartnerMonthDetail(const QModelIndex &srcIndex, int viewMode);
    void showDebtContextMenu(const QPoint &pos);
    bool selectedDebtPartner(int *partnerId, QString *partnerName, double *amount) const;
    double partnerClosingBalance(int partnerId, int partnerCol, int balanceCol) const;

    bool mDebtRedeemActionInserted = false;
};

#endif // RDEBTS_H
