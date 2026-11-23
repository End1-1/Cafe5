#pragma once

#include <QDialog>
#include <QShowEvent>

#include "dlgstoreinputpayment.h"

namespace Ui
{
class DlgSalaryPay;
}

class DlgSalaryPay : public QDialog
{
    Q_OBJECT

public:
    explicit DlgSalaryPay(QWidget *parent = nullptr);
    ~DlgSalaryPay() override;

    void setEmployee(int staffId, const QString &name, double debt);

    int staffId() const;
    double amount() const;
    int cashboxId() const;
    int paymentTypeId() const;
    QString cashboxName() const;

private slots:
    void tryAccept();
    void onPaymentChanged(int index);
    void onPaymentConfigClicked();

private:
    void initPayment();
    void rebuildPaymentCombo();
    void selectPayment(const StorePaymentPreset &preset);
    QVector<QPair<int, QString>> loadCashboxList() const;
    void showEvent(QShowEvent *event) override;

    Ui::DlgSalaryPay *ui;
    int mStaffId = 0;
    StorePaymentOptions mPaymentOptions;
    QVector<StorePaymentPreset> mPaymentPresets;
    StorePaymentPreset mCurrentPayment;
};
