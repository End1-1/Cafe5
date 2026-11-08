#pragma once

#include "c5dialog.h"

class QLineEdit;
class QDoubleSpinBox;
class QLabel;

class C5CashTransfer : public C5Dialog
{
    Q_OBJECT

public:
    explicit C5CashTransfer(C5User *user, QWidget *parent = nullptr);
    ~C5CashTransfer() override;

    void setSourceCashbox(int cashboxId, const QString &name);
    void setCurrencyId(int currencyId);

private slots:
    void on_btnSource_clicked();
    void on_btnDest_clicked();
    void on_btnSave_clicked();
    void on_btnCancel_clicked();

private:
    void choosePayment(bool source);
    void loadSourceBalance();
    QLineEdit *mLeSource = nullptr;
    QLineEdit *mLeDest = nullptr;
    QLineEdit *mLeComment = nullptr;
    QLabel *mLbBalance = nullptr;
    QDoubleSpinBox *mAmount = nullptr;

    int mSourceId = 0;
    int mDestId = 0;
    int mSourcePaymentTypeId = 0;
    int mDestPaymentTypeId = 0;
    int mCurrencyId = 1;
};
