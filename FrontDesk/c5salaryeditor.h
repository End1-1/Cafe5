#pragma once

#include "c5widget.h"
#include "dlgstoreinputpayment.h"
#include <QDate>
#include <QShowEvent>

class QJsonObject;

namespace Ui {
class C5SalaryEditor;
}

class C5SalaryEditor : public C5Widget
{
    Q_OBJECT

public:
    explicit C5SalaryEditor(QWidget *parent = nullptr);
    ~C5SalaryEditor() override;

    QToolBar *toolBar() override;

    /** Opens salary accrual document (f_type = 1). */
    void open(const QDate &date);

private slots:
    void on_btnAddStaff_clicked();
    void on_btnRemoveStaff_clicked();
    void on_btnChangePosition_clicked();
    void on_btnPaymentConfig_clicked();
    void on_cbPayment_currentIndexChanged(int index);
    void autofillDocument();
    void calculateDocument();
    void saveDocument();
    void removeDocument();

private:
    enum Columns {
        colDbId = 0,
        colPositionId,
        colStaffId,
        colNum,
        colPosition,
        colName,
        colTimeIn,
        colTimeOut,
        colFixed,
        colDishBase,
        colCalculated,
        colBonus,
        colFine,
        colTotal,
        colToPay,
        colPayment,
        colCount
    };

    Ui::C5SalaryEditor *ui;

    void initTable();
    void recalcTotal();
    void updateRowTotal(int row);
    void updateRowToPay(int row);
    void setPriorDebt(int row, double priorDebt);
    double priorDebtOf(int row) const;
    void appendStaffRow(int staffId, const QString &staffName, int positionId, const QString &positionName,
                        const QString &timeIn = QString(), const QString &timeOut = QString(),
                        double priorDebt = 0);
    void fillRow(int row, int dbId, int staffId, const QString &staffName, int positionId, const QString &positionName,
                 const QString &timeIn, const QString &timeOut, double fixed, double calculated, double bonus,
                 double fine, double priorDebt = 0, double payment = 0);
    void setTimeCell(int row, int col, const QString &value);
    double rowTotal(int row) const;
    void applyCalculatedRow(int row, double fixed, double dishBase, double calculated, double fine, double total);
    void showDishSalesDetail(int row);
    int countSamePositionRows(int positionId) const;
    QString buildPrintHtml() const;
    void initPaymentSource();
    void applyPaymentSource(const QJsonObject &payment);
    void selectPayment(const StorePaymentPreset &preset);
    void rebuildPaymentCombo();
    QVector<QPair<int, QString>> loadCashboxList() const;
    void sendSave(QJsonObject params);
    double paymentTotal() const;

protected slots:
    void print() override;

protected:
    void showEvent(QShowEvent *e) override;

private:
    bool mLoadOnShow = false;
    bool mPaymentNamesLoaded = false;
    QDate mOpenDate;
    StorePaymentOptions mPaymentOptions;
    QVector<StorePaymentPreset> mPaymentPresets;
    StorePaymentPreset mCurrentPayment;
};
