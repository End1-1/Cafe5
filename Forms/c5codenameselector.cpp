#include "c5codenameselector.h"
#include "ui_c5codenameselector.h"
#include <QGridLayout>
#include <QLayout>
#include <QSizePolicy>

C5CodeNameSelector::C5CodeNameSelector(QWidget *parent)
    : QFrame(parent), ui(new Ui::C5CodeNameSelector)
{
    ui->setupUi(this);
    setFrameStyle(QFrame::NoFrame);
    setFrameShape(QFrame::NoFrame);
    setLineWidth(0);
    setMidLineWidth(0);
    setStyleSheet("QFrame { border: 0px; }");
    ui->lbName->clear();
}

C5CodeNameSelector::~C5CodeNameSelector() { delete ui; }

void C5CodeNameSelector::setCodeAndName(int code, const QString &name)
{
    if(code <= 0) {
        ui->leCode->clear();
        ui->lbName->clear();
        syncWrappedNameHeight();
        return;
    }
    ui->leCode->setInteger(code);
    ui->lbName->setText(name);
    syncWrappedNameHeight();
}

void C5CodeNameSelector::setName(const QString &name)
{
    ui->lbName->setText(name);
    syncWrappedNameHeight();
}

QString C5CodeNameSelector::name() const
{
    return ui->lbName->text();
}

QString C5CodeNameSelector::selectorName() const
{
    return mSelectorName;
}

void C5CodeNameSelector::setSelectorName(const QString &s)
{
    if(mSelectorName == s)
        return;

    mSelectorName = s;
    ui->lbSelectorName->setText(s);
    emit selectorNameChanged();
}

void C5CodeNameSelector::setNameWordWrap(bool wrap)
{
    if(mNameWordWrap == wrap) {
        return;
    }
    mNameWordWrap = wrap;
    ui->lbName->setWordWrap(wrap);
    ui->gridLayout->removeWidget(ui->lbName);
    if(!wrap) {
        ui->gridLayout->addWidget(ui->lbName, 0, 2);
        ui->lbName->setMinimumSize(0, 0);
        ui->lbName->setMaximumHeight(QWIDGETSIZE_MAX);
        ui->lbName->setSizePolicy(QSizePolicy::Expanding, QSizePolicy::Preferred);
        ui->lbName->setAlignment(Qt::AlignLeft | Qt::AlignVCenter);
        return;
    }
    ui->gridLayout->addWidget(ui->lbName, 1, 0, 1, 3);

    ui->lbName->setAlignment(Qt::AlignLeft | Qt::AlignTop);
    ui->lbName->setMinimumWidth(0);
    ui->lbName->setSizePolicy(QSizePolicy::Ignored, QSizePolicy::Fixed);
    syncWrappedNameHeight();
}

void C5CodeNameSelector::syncWrappedNameHeight()
{
    if(!mNameWordWrap) {
        return;
    }
    if(ui->lbName->text().trimmed().isEmpty()) {
        if(ui->lbName->maximumHeight() != 0) {
            ui->lbName->setMinimumHeight(0);
            ui->lbName->setMaximumHeight(0);
        }
        return;
    }
    const int w = wrappedNameWidth();
    if(w < 40) {
        return;
    }
    const int h = qMax(ui->lbName->fontMetrics().height(), ui->lbName->heightForWidth(w));
    if(ui->lbName->minimumHeight() == h && ui->lbName->maximumHeight() == h) {
        return;
    }
    ui->lbName->setMinimumHeight(h);
    ui->lbName->setMaximumHeight(h);
}

int C5CodeNameSelector::wrappedNameWidth() const
{
    if(ui->lbName->width() >= 40) {
        return ui->lbName->width();
    }
    QWidget *top = window();
    if(!top) {
        return 0;
    }
    int width = top->width();
    if(QLayout *lay = top->layout()) {
        const QMargins m = lay->contentsMargins();
        width -= m.left() + m.right();
    }
    return width;
}

void C5CodeNameSelector::resizeEvent(QResizeEvent *event)
{
    QFrame::resizeEvent(event);
    syncWrappedNameHeight();
}

QPoint C5CodeNameSelector::getPosition() const
{
    if (property("center").toBool()) {
        return {-1, -1};
    }
    QPoint p = ui->leCode->mapToGlobal(QPoint(0, ui->leCode->height()));
    return p;
}

int C5CodeNameSelector::value()
{
    return ui->leCode->getInteger();
}

void C5CodeNameSelector::on_btnOpenSelector_clicked()
{
    if(selectorCallback)
        selectorCallback(this);
}
