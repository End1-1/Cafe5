#include "dlgconfirmnumber.h"
#include "ui_dlgconfirmnumber.h"
#include "c5message.h"
#include <QRandomGenerator>

DlgConfirmNumber::DlgConfirmNumber(const QString &title, const QString &message, QWidget *parent)
    : QDialog(parent)
    , ui(new Ui::DlgConfirmNumber)
{
    ui->setupUi(this);
    setWindowTitle(title);
    ui->lbMessage->setText(message);

    const int code = QRandomGenerator::global()->bounded(1000, 10000);
    mExpectedCode = QString::number(code);
    ui->lbCode->setText(mExpectedCode);
    ui->leCode->setFocus();

    connect(ui->buttonBox, &QDialogButtonBox::accepted, this, &DlgConfirmNumber::tryAccept);
    connect(ui->buttonBox, &QDialogButtonBox::rejected, this, &QDialog::reject);
    connect(ui->leCode, &QLineEdit::returnPressed, this, &DlgConfirmNumber::tryAccept);
}

DlgConfirmNumber::~DlgConfirmNumber()
{
    delete ui;
}

bool DlgConfirmNumber::ask(QWidget *parent, const QString &title, const QString &message)
{
    DlgConfirmNumber dlg(title, message, parent);
    return dlg.exec() == QDialog::Accepted;
}

void DlgConfirmNumber::tryAccept()
{
    if(ui->leCode->text().trimmed() != mExpectedCode) {
        C5Message::error(tr("Confirmation number does not match"));
        ui->leCode->selectAll();
        ui->leCode->setFocus();
        return;
    }
    accept();
}
