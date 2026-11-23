#ifndef RCASHMOVEMENT_H
#define RCASHMOVEMENT_H

#include "rabstracteditorreport.h"
#include <QModelIndex>
#include <QPoint>

class RCashMovement : public RAbstractEditorReport
{
    Q_OBJECT
public:
    RCashMovement(const QString &title, QIcon icon, const QString &editorName);

    QToolBar* toolBar() override;

protected:
    void newData() override;

private:
    void openCashTransfer();

    void openCashDiscrepancy(const QModelIndex &index);

    bool detailedMovement() const;

    void openCashSource(const QModelIndex &srcIndex);

    void openStoreDocument(const QString &id);

    void openSalaryPayment(const QString &uuid);

    void openSaleOrder(const QString &id);

    void openCashDocument(int opId);

private slots:
    void showCashContextMenu(const QPoint &pos);

protected slots:
    void on_tbl_doubleClicked(const QModelIndex &index) override;
};

#endif // RCASHMOVEMENT_H
