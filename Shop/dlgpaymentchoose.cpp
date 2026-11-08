#include "dict_payment_type.h"
#include "dlgpaymentchoose.h"
#include <QCoreApplication>
#include <QDoubleValidator>
#include <QShortcut>
#include <QStyle>
#include "arcusclient.h"
#include "c5message.h"
#include "c5utils.h"
#include "nloadingdlg.h"
#include "struct_fiscal_machine.h"
#include "struct_workstationitem.h"
#include "ui_dlgpaymentchoose.h"
#include <QKeyEvent>
#include <QTimer>
#include "working.h"

DlgPaymentChoose::DlgPaymentChoose(C5User *user) :
    C5ShopDialog(user),
    ui(new Ui::DlgPaymentChoose)
{
    ui->setupUi(this);
    ui->leCard->setValidator(new QDoubleValidator(0, 1000000000, 2));
    ui->leCash->setValidator(new QDoubleValidator(0, 1000000000, 2));
    ui->leIdram->setValidator(new QDoubleValidator(0, 1000000000, 2));
    ui->leTelcell->setValidator(new QDoubleValidator(0, 1000000000, 2));
    ui->leBankTransfer->setValidator(new QDoubleValidator(0, 1000000000, 2));
    ui->leDebt->setValidator(new QDoubleValidator(0, 1000000000, 2));
    ui->leCashIn->setValidator(new QDoubleValidator(0, 1000000000, 2));
    ui->leChange->setValidator(new QDoubleValidator(0, 1000000000, 2));
    ui->lePrepaid->setValidator(new QDoubleValidator(0, 1000000000, 2));
    fMaxPrepaid = 0;
    auto *s = new QShortcut(QKeySequence(Qt::Key_F12), this);
    s->setAutoRepeat(false);
    s->setContext(Qt::WidgetWithChildrenShortcut);
    connect(s, &QShortcut::activated, this, &DlgPaymentChoose::checkFiscal);
#ifdef QT_DEBUG
    auto *sDebug = new QShortcut(QKeySequence(Qt::Key_F11), this);
    sDebug->setAutoRepeat(false);
    sDebug->setContext(Qt::WidgetWithChildrenShortcut);
    connect(sDebug, &QShortcut::activated, this, &DlgPaymentChoose::checkFiscal);
#endif
    adjustSize();
}

DlgPaymentChoose::~DlgPaymentChoose()
{
    delete ui;
}

bool DlgPaymentChoose::getValues(C5User *user,
                                 double total,
                                 double &cash,
                                 double &card,
                                 double &idram,
                                 double &telcell,
                                 double &bank,
                                 double &prepaid,
                                 double &debt,
                                 double &cashin,
                                 double &change,
                                 bool &fiscal,
                                 bool readOnlyPrepaid,
                                 double maxPrepaid,
                                 QJsonObject *pinpadResponse,
                                 const QJsonObject *stationConfig)
{
    DlgPaymentChoose d(user);
    WorkstationItem station;
    if (stationConfig) {
        station.data = *stationConfig;
    } else {
        station = mWorkStation;
    }
    d.fAlwaysFiscal = getFiscalMachine(station.fiscalMachineId()).autoFiscal;
    d.ui->leTotal->setDouble(total);

    const bool noPaymentChosen = cash < 0.001 && card < 0.001 && idram < 0.001
                                 && telcell < 0.001 && bank < 0.001 && debt < 0.001;
    if (noPaymentChosen) {
        cash = total - prepaid;
        if (cash < 0) {
            cash = 0;
        }
    }

    d.ui->leCash->setDouble(cash);
    d.ui->leCard->setDouble(card);
    d.ui->leBankTransfer->setDouble(bank);
    d.ui->leIdram->setDouble(idram);
    d.ui->leTelcell->setDouble(telcell);
    d.ui->lePrepaid->setDouble(prepaid);
    d.ui->leDebt->setDouble(debt);
    d.ui->leCashIn->setDouble(cashin);
    d.ui->leChange->setDouble(change);
    d.ui->leCash->setFocus();
    d.ui->leCash->setSelection(0, 20);
    d.fFiscal = d.fAlwaysFiscal ? true : fiscal;
    d.fMaxPrepaid = maxPrepaid;
    d.ui->lePrepaid->setReadOnly(readOnlyPrepaid);
    d.ui->btnPrepaid->setEnabled(!readOnlyPrepaid);
    d.applyStationPayments(stationConfig);
    if (d.fAlwaysFiscal) {
        d.fFiscal = true;
    }
    d.setFiscalStyle();
    d.countChange();

    if (Working *shop = Working::working()) {
        shop->setRegisterSaleShortcutEnabled(false);
    }

    // if(maxPrepaid < 1 && __c5config.fMainJson["prepaid_only_by_gift"].toBool()) {
    //     d.ui->lePrepaid->setEnabled(false);
    //     d.ui->btnPrepaid->setEnabled(false);
    // }

    const int dialogResult = d.exec();
    if (Working *shop = Working::working()) {
        shop->setRegisterSaleShortcutEnabled(true);
    }

    if(dialogResult == QDialog::Accepted) {
        cash = d.ui->leCash->getDouble();
        card = d.ui->leCard->getDouble();
        bank = d.ui->leBankTransfer->getDouble();
        idram = d.ui->leIdram->getDouble();
        telcell = d.ui->leTelcell->getDouble();
        prepaid = d.ui->lePrepaid->getDouble();
        debt = d.ui->leDebt->getDouble();
        cashin = d.ui->leCashIn->getDouble();
        change = d.ui->leChange->getDouble();
        fiscal = d.fFiscal;
        if (pinpadResponse) {
            *pinpadResponse = d.fPinpadResponse;
        }
        return true;
    }

    return false;
}

bool DlgPaymentChoose::keyEnter()
{
    on_btnPay_clicked();
    return true;
}

void DlgPaymentChoose::applyStationPayments(const QJsonObject *stationConfig)
{
    if (!stationConfig) {
        return;
    }
    WorkstationItem station;
    station.data = *stationConfig;
    auto hideTender = [&station](int paymentType, auto *edit, QWidget *button) {
        if (station.allowsPaymentType(paymentType)) {
            return;
        }
        edit->setDouble(0);
        edit->setVisible(false);
        if (button) {
            button->setVisible(false);
        }
    };
    hideTender(PAYMENT_TYPE_CASH, ui->leCash, ui->btnCash);
    hideTender(PAYMENT_TYPE_CARD, ui->leCard, ui->btnCard);
    hideTender(PAYMENT_TYPE_BANK, ui->leBankTransfer, ui->btnBankTransfer);
    hideTender(PAYMENT_TYPE_IDRAM, ui->leIdram, ui->btnIdram);
    hideTender(PAYMENT_TYPE_TELCELL, ui->leTelcell, ui->btnTelcell);
    hideTender(PAYMENT_TYPE_DEBT, ui->leDebt, ui->btnDebt);
    hideTender(PAYMENT_TYPE_PREPAID, ui->lePrepaid, ui->btnPrepaid);
    if (!station.allowsPaymentType(PAYMENT_TYPE_CASH)) {
        ui->leCashIn->setVisible(false);
        ui->leChange->setVisible(false);
    }
}

void DlgPaymentChoose::setFiscal(bool on)
{
    fFiscal = fAlwaysFiscal ? true : on;
    setFiscalStyle();
}

void DlgPaymentChoose::setFiscalStyle()
{
    if(fFiscal) {
        setStyleSheet("");
    } else {
        setStyleSheet("background:qlineargradient(spread:reflect, x1:0.449, y1:0, x2:0.511, y2:1, stop:0 rgba(210, 255, 197, 255), stop:1 rgba(238, 238, 238, 255))");
    }

    style()->polish(this);
}

void DlgPaymentChoose::toggleFiscal()
{
    checkFiscal();
}

void DlgPaymentChoose::checkFiscal()
{
    if (fFiscalTogglePending) {
        return;
    }
    fFiscalTogglePending = true;
    QTimer::singleShot(0, this, [this]() { fFiscalTogglePending = false; });

    if (fAlwaysFiscal) {
        setFiscal(true);
        return;
    }

    setFiscal(!fFiscal);
}

void DlgPaymentChoose::keyPressEvent(QKeyEvent *e)
{
    if (!e->isAutoRepeat() && (e->key() == Qt::Key_F12
#ifdef QT_DEBUG
                                || e->key() == Qt::Key_F11
#endif
                                )) {
        checkFiscal();
        e->accept();
        return;
    }

    C5ShopDialog::keyPressEvent(e);
}

void DlgPaymentChoose::on_btnBack_clicked()
{
    reject();
}

void DlgPaymentChoose::on_btnCash_clicked()
{
    clearAll(ui->leCash);
    setFiscalStyle();
}

void DlgPaymentChoose::clearAll(QLineEdit *le)
{
    ui->leCash->clear();
    ui->leCard->clear();
    ui->leBankTransfer->clear();
    ui->leIdram->clear();
    ui->leTelcell->clear();
    ui->lePrepaid->clear();
    ui->leDebt->clear();
    le->setText(ui->leTotal->text());

    if(ui->lePrepaid == le) {
        if(ui->lePrepaid->getDouble() > fMaxPrepaid && fMaxPrepaid > 1) {
            ui->lePrepaid->setDouble(fMaxPrepaid);
        }
    }
}

void DlgPaymentChoose::countChange()
{
    double diff = ui->leCashIn->getDouble()
                  - ui->leCash->getDouble();

    if(diff > ui->leCashIn->getDouble()) {
        diff = ui->leCashIn->getDouble();
    }

    ui->leChange->setDouble(diff > 0.001 ? diff : 0);
}

void DlgPaymentChoose::on_btnCard_clicked()
{
    setFiscal(true);
    clearAll(ui->leCard);
}

void DlgPaymentChoose::on_btnIdram_clicked()
{
    setFiscal(true);
    clearAll(ui->leIdram);
}

void DlgPaymentChoose::on_btnTelcell_clicked()
{
    setFiscal(true);
    clearAll(ui->leTelcell);
}

void DlgPaymentChoose::on_btnPrepaid_clicked()
{
    setFiscal(true);
    clearAll(ui->lePrepaid);
}

void DlgPaymentChoose::on_btnDebt_clicked()
{
    setFiscal(false);
    clearAll(ui->leDebt);
}

void DlgPaymentChoose::on_leCashIn_textChanged(const QString &arg1)
{
    Q_UNUSED(arg1);
    countChange();
}

void DlgPaymentChoose::on_btnBankTransfer_clicked()
{
    setFiscal(false);
    clearAll(ui->leBankTransfer);
}

void DlgPaymentChoose::on_btnPay_clicked()
{
    double value = ui->leCash->getDouble() + ui->leCard->getDouble() + ui->leIdram->getDouble() + ui->leTelcell->getDouble()
                   + ui->leBankTransfer->getDouble() + ui->lePrepaid->getDouble() + ui->leDebt->getDouble();

    if(value > ui->leTotal->getDouble() || value < ui->leTotal->getDouble()) {
        C5Message::error(tr("Check amounts"));
        return;
    }

    fPinpadResponse = QJsonObject();
    if (ui->leCard->getDouble() > 0.001 && mWorkStation.isArcusConfigured()) {
        QString error;
        if (!processArcusCardPayment(error)) {
            C5Message::error(error);
            return;
        }
    }

    accept();
}

bool DlgPaymentChoose::processArcusCardPayment(QString &error)
{
    const double card = ui->leCard->getDouble();
    const qint64 amountMinor = qRound64(card * 100.0);
    NLoadingDlg loading(tr("Card payment"), this);
    loading.show();
    QCoreApplication::processEvents();

    QJsonObject response;
    const bool ok = ArcusClient::chargeCard(mWorkStation.arcusAddress(),
                                            mWorkStation.arcusPort(),
                                            mWorkStation.arcusKey(),
                                            amountMinor,
                                            response,
                                            error);
    loading.close();

    if (!ok) {
        return false;
    }

    fPinpadResponse = response;
    return true;
}

void DlgPaymentChoose::on_leCash_textChanged(const QString &arg1)
{
    Q_UNUSED(arg1);
    countChange();
}

void DlgPaymentChoose::on_leCard_textChanged(const QString &arg1)
{
    Q_UNUSED(arg1);
    countChange();

    if(str_float(arg1) > 0.001) {
        setFiscal(true);
    }
}

void DlgPaymentChoose::on_leBankTransfer_textChanged(const QString &arg1)
{
    Q_UNUSED(arg1);

    if(str_float(arg1) > 0.001) {
        setFiscal(false);
    }

    countChange();
}

void DlgPaymentChoose::on_leIdram_textChanged(const QString &arg1)
{
    Q_UNUSED(arg1);
    countChange();

    if(str_float(arg1) > 0.001) {
        setFiscal(true);
    }
}

void DlgPaymentChoose::on_leTelcell_textChanged(const QString &arg1)
{
    Q_UNUSED(arg1);
    countChange();

    if(str_float(arg1) > 0.001) {
        setFiscal(true);
    }
}

void DlgPaymentChoose::on_lePrepaid_textChanged(const QString &arg1)
{
    Q_UNUSED(arg1);

    if(arg1.toDouble() > fMaxPrepaid && fMaxPrepaid > 1) {
        ui->lePrepaid->setDouble(fMaxPrepaid);
    }

    countChange();
}

void DlgPaymentChoose::on_leDebt_textChanged(const QString &arg1)
{
    Q_UNUSED(arg1);
    countChange();
}

void DlgPaymentChoose::on_leCash_returnPressed()
{
    focusNextChild();
}

void DlgPaymentChoose::on_leCard_returnPressed()
{
    focusNextChild();
}

void DlgPaymentChoose::on_leBankTransfer_returnPressed()
{
    focusNextChild();
}

void DlgPaymentChoose::on_leIdram_returnPressed()
{
    focusNextChild();
}

void DlgPaymentChoose::on_leTelcell_returnPressed()
{
    focusNextChild();
}

void DlgPaymentChoose::on_lePrepaid_returnPressed()
{
    focusNextChild();
}

void DlgPaymentChoose::on_leDebt_returnPressed()
{
    focusNextChild();
}

void DlgPaymentChoose::on_leCashIn_returnPressed()
{
    focusNextChild();
}

void DlgPaymentChoose::on_leChange_returnPressed()
{
    focusNextChild();
}

void DlgPaymentChoose::on_leCredit_returnPressed()
{
    focusNextChild();
}

void DlgPaymentChoose::on_btnCashRemain_clicked()
{
    ui->leCash->setDouble(ui->leTotal->getDouble() - ui->leCard->getDouble() - ui->lePrepaid->getDouble());
}
