#include "nloadingdlg.h"
#include "ui_nloadingdlg.h"
#include <QTimer>

NLoadingDlg::NLoadingDlg(const QString &title, QWidget *parent) :
    QDialog(parent, Qt::FramelessWindowHint),
    ui(new Ui::NLoadingDlg),
    mSecond(0)
{
    ui->setupUi(this);
    setObjectName(QStringLiteral("NLoadingDlg"));
    setAttribute(Qt::WA_StyledBackground, true);
    setStyleSheet(QStringLiteral(
        "QDialog#NLoadingDlg {"
        "border: 1px solid #ffffff;"
        "border-radius: 0px;"
        "}"));
    ui->lbTitle->setText(title);
    auto *t = new QTimer(this);
    connect(t, &QTimer::timeout, this, &NLoadingDlg::timeout);
    t->start(1000);
    ui->wp->startAnimation();
}

NLoadingDlg::~NLoadingDlg()
{
    delete ui;
}

void NLoadingDlg::open()
{
    mSecond = 0;
    setWindowModality(Qt::ApplicationModal);

    setWindowFlags(windowFlags() | Qt::WindowStaysOnTopHint);

    show();
    raise();
    activateWindow();
}

void NLoadingDlg::reject()
{
    hide();
}

void NLoadingDlg::accept()
{
    hide();
}

void NLoadingDlg::resetSeconds()
{
    mSecond = 0;
    ui->label->setText(QString("%1 sec").arg(mSecond));
    open();
}

void NLoadingDlg::setTitle(const QString &title)
{
    ui->lbTitle->setText(title);
    ui->lbTitle->setWordWrap(true);
    ui->lbTitle->setAlignment(Qt::AlignHCenter | Qt::AlignVCenter);
    if (title.contains(QLatin1Char('\n')) && width() < 360) {
        setMinimumSize(360, 160);
        adjustSize();
        if (QWidget *host = parentWidget()) {
            const QRect area = host->window()->geometry();
            move(area.center() - rect().center());
        }
    }
}

void NLoadingDlg::hide()
{
    // Do not touch setWindowModality here — calling it on a dialog that is
    // already tearing down (deleteLater / ~NInterface) crashes in QWidget::data.
    QWidget::hide();
    mSecond = 0;
}

void NLoadingDlg::timeout()
{
    mSecond++;
    ui->label->setText(QString("%1 sec").arg(mSecond));

    if(mSecond == 1) {
        //   QDialog::open();
    }
}
