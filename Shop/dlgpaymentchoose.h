#ifndef DLGPAYMENTCHOOSE_H
#define DLGPAYMENTCHOOSE_H

#include "c5shopdialog.h"
#include <QJsonObject>
#include <qcoreapplication.h>

namespace Ui
{
class DlgPaymentChoose;
}

class QKeyEvent;
class QLineEdit;

class DlgPaymentChoose : public C5ShopDialog
{
    Q_OBJECT

public:
    explicit DlgPaymentChoose(C5User *user);

    ~DlgPaymentChoose();

    static bool getValues(C5User *user, double total, double& cash, double& card, double& idram, double& telcell, double& bank,
                          double& prepaid, double& debt, double& cashin, double& change,
                          bool &fiscal, bool readOnlyPrepaid, double maxPrepaid,
                          QJsonObject *pinpadResponse = nullptr,
                          const QJsonObject *stationConfig = nullptr);

    virtual bool keyEnter() override;

    void toggleFiscal();

protected:
    void keyPressEvent(QKeyEvent *e) override;

private:
    bool fFiscal = false;

    /** Fiscal machine «Միշտ ֆիսկալ». F12 cannot turn printing off. */
    bool fAlwaysFiscal = false;

    bool fFiscalTogglePending = false;

    void setFiscal(bool on);

    QJsonObject fPinpadResponse;

    bool processArcusCardPayment(QString &error);

    void setFiscalStyle();

    void clearAll(QLineEdit *le);

    void countChange();

    void applyStationPayments(const QJsonObject *stationConfig);

    Ui::DlgPaymentChoose* ui;

    double fMaxPrepaid;

private slots:
    void checkFiscal();

    void on_btnCashRemain_clicked();

    void on_btnBack_clicked();

    void on_btnCash_clicked();

    void on_btnCard_clicked();

    void on_btnIdram_clicked();

    void on_btnTelcell_clicked();

    void on_btnPrepaid_clicked();

    void on_btnDebt_clicked();

    void on_leCashIn_textChanged(const QString &arg1);

    void on_btnBankTransfer_clicked();

    void on_btnPay_clicked();

    void on_leCash_textChanged(const QString &arg1);

    void on_leCard_textChanged(const QString &arg1);

    void on_leBankTransfer_textChanged(const QString &arg1);

    void on_leIdram_textChanged(const QString &arg1);

    void on_leTelcell_textChanged(const QString &arg1);

    void on_lePrepaid_textChanged(const QString &arg1);

    void on_leDebt_textChanged(const QString &arg1);

    void on_leCash_returnPressed();

    void on_leCard_returnPressed();

    void on_leBankTransfer_returnPressed();

    void on_leIdram_returnPressed();

    void on_leTelcell_returnPressed();

    void on_lePrepaid_returnPressed();

    void on_leDebt_returnPressed();

    void on_leCashIn_returnPressed();

    void on_leChange_returnPressed();

    void on_leCredit_returnPressed();
};

#endif // DLGPAYMENTCHOOSE_H
