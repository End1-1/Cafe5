#include "waiterdishwidget.h"
#include <QPaintEvent>
#include <QPainter>
#include <QPushButton>
#include <QSignalBlocker>
#include <QStyle>
#include "c5utils.h"
#include "dict_dish_state.h"
#include "dict_goods_types.h"
#include "dlgstartstophourly.h"
#include "format_date.h"
#include "ui_waiterdishwidget.h"
#include <QMouseEvent>

WaiterDishWidget::WaiterDishWidget(const WaiterDish &d, bool showRemoved, QWidget *parent) :
    WaiterOrderItemWidget(d, parent),
    mShowRemoved(showRemoved),
    ui(new Ui::WaiterDishWidget)
{
    ui->setupUi(this);
    ui->wmodificators->setVisible(false);
    ui->btnChecked->setVisible(false);
    ui->btnPause->setVisible(false);
    ui->btnEditPackage->setVisible(d.type == GOODS_TYPE_PACKAGE);
    ui->wMargin->setVisible(!d.parent.isEmpty());
    updateDish(d);
    adjustSize();
    QFont f(font());
    f.setBold(true);
    ui->lbQty1->setFont(f);
    ui->lbComment->installEventFilter(this);
    ui->lbQty1->installEventFilter(this);
    ui->lbTimeOfDish->installEventFilter(this);
    ui->lbTotal->installEventFilter(this);
    ui->lbComplimentary->setVisible(false);
    ui->lbEmarks->setVisible(!d.emarks().isEmpty());
    ui->lbPackageDelta->setVisible(d.type == GOODS_TYPE_PACKAGE);
    installEventFilter(this);
}

WaiterDishWidget::~WaiterDishWidget()
{
    delete ui;
}

void WaiterDishWidget::setDisplayContext(bool bistroMode, bool isPreorder,
                                         double orderServiceFactor, double orderDiscountFactor)
{
    mBistroMode = bistroMode;
    mIsPreorder = isPreorder;
    mOrderServiceFactor = orderServiceFactor;
    mOrderDiscountFactor = orderDiscountFactor;
}

void WaiterDishWidget::setGuestSectionHeader(const QString &title)
{
    const bool on = !title.trimmed().isEmpty();
    ui->lbGuestSection->setVisible(on);
    if (on) {
        ui->lbGuestSection->setText(title);
    }
}

void WaiterDishWidget::pulish()
{
    ui->lbTimeOfDish->style()->unpolish(ui->lbTimeOfDish);
    ui->lbTotal->style()->unpolish(ui->lbTotal);
    ui->lbComment->style()->unpolish(ui->lbComment);
    ui->lbQty1->style()->unpolish(ui->lbQty1);
    ui->btnDish->style()->unpolish(ui->btnDish);
    ui->lbTimeOfDish->style()->polish(ui->lbTimeOfDish);
    ui->lbTotal->style()->polish(ui->lbTotal);
    ui->lbComment->style()->polish(ui->lbComment);
    ui->lbQty1->style()->polish(ui->lbQty1);
    ui->btnDish->style()->polish(ui->btnDish);
}

void WaiterDishWidget::updateDish(WaiterDish value)
{
    WaiterOrderItemWidget::updateDish(value);
    ui->wMargin->setVisible(!mOrderItem.parent.isEmpty());
    QString name = mOrderItem.dishName;

    if(!mOrderItem.fromTable().isEmpty()) {
        name = QString("(%1) %2").arg(mOrderItem.fromTable(), name);
    }

    ui->btnDish->setText(name);
    ui->btnPause->setVisible(value.isHourlyPayment());
    QDateTime dt = mOrderItem.isPrinted() ?
                   str_to_datetime(mOrderItem.appendedTime()) :
                   str_to_datetime(mOrderItem.appendedTime());
    QString dd = dt.date() == QDate::currentDate() ? dt.toString(FORMAT_TIME_TO_SHORT_STR) :
                 QString("<html><body><p align=\"center\" "
            "style=\" margin-top:0px; margin-bottom:0px; margin-left:0px; margin-right:0px; -qt-block-indent:0; text-indent:0px;\"> "
            "<span style=\" font-size:8pt;\">%1</span></p>\n<p align=\"center\" "
            "style=\" margin-top:0px; margin-bottom:12px; margin-left:0px; margin-right:0px; -qt-block-indent:0; text-indent:0px;\"> "
            "<span style=\" font-size:8pt;\">%2</span></p></body></html>")
                 .arg(dt.date().toString(FORMAT_DATE_TO_STR), dt.time().toString(FORMAT_TIME_TO_STR));
    ui->lbTimeOfDish->setText(mOrderItem.state == DISH_STATE_OK ? dd : "-");

    if(mOrderItem.state == DISH_STATE_NONE) {
        setVisible(false);
    } else {
        ui->lbEmarks->setVisible(!mOrderItem.emarks().isEmpty());
        ui->lbComplimentary->setVisible(mOrderItem.complimentary());
        ui->lbQty1->setText(float_str(mOrderItem.qty, 3));
        {
            const double lineTotal = mOrderItem.lineSubtotal(mIsPreorder, mBistroMode);
            ui->lbTotal->setText(float_str(lineTotal, 2));
        }
        {
            const QStringList modNames = mOrderItem.selectedModificatorNames();
            QString commentHtml = mOrderItem.comment();
            if (!modNames.isEmpty()) {
                if (!commentHtml.isEmpty()) {
                    commentHtml += QStringLiteral("<br>");
                }
                commentHtml += modNames.join(QStringLiteral(", "));
            }
            if (!mOrderItem.removeReason().isEmpty()) {
                if (!commentHtml.isEmpty()) {
                    commentHtml += QStringLiteral("<br>");
                }
                commentHtml += mOrderItem.removeReason();
            }
            ui->lbComment->setVisible(!commentHtml.isEmpty());
            ui->lbComment->setText(commentHtml);
        }

        if(mOrderItem.state == DISH_STATE_OK) {
            setVisible(true);
            /* Reused row may keep removed (3) or set (4) styles from a previous dish. */
            ui->orderDishFrame->setProperty("state", QVariant());
            ui->lbComment->setProperty("state", QVariant());
            ui->lbTimeOfDish->setProperty("state", QVariant());
            ui->btnDish->setProperty("state", QVariant());
            ui->lbTotal->setProperty("state", QVariant());
            ui->lbQty1->setProperty("state", mOrderItem.isPrinted() ? "1" : "0");
            ui->orderDishFrame->style()->unpolish(ui->orderDishFrame);
            ui->orderDishFrame->style()->polish(ui->orderDishFrame);
            ui->lbQty1->style()->polish(ui->lbQty1);
            ui->lbPackageDelta->setText(float_str(mOrderItem.packageNominalDelta, 2));
            pulish();
        } else if(mOrderItem.state == DISH_STATE_SET) {
            setVisible(true);
            ui->orderDishFrame->setProperty("state", "4");
            ui->lbTimeOfDish->setText(mOrderItem.removedTime());
            ui->lbComment->setProperty("state", "4");
            ui->lbQty1->setProperty("state", "4");
            ui->lbTimeOfDish->setProperty("state", "4");
            ui->btnDish->setProperty("state", "4");
            ui->lbTotal->setProperty("state", "4");
            pulish();
        } else {
            setVisible(mShowRemoved);
            ui->orderDishFrame->setProperty("state", "3");
            ui->lbTimeOfDish->setText(mOrderItem.removedTime());
            ui->lbComment->setProperty("state", "3");
            {
                const QStringList modNames = mOrderItem.selectedModificatorNames();
                QString commentHtml = mOrderItem.comment();
                if (!modNames.isEmpty()) {
                    if (!commentHtml.isEmpty()) {
                        commentHtml += QStringLiteral("<br>");
                    }
                    commentHtml += modNames.join(QStringLiteral(", "));
                }
                if (!mOrderItem.removeReason().isEmpty()) {
                    if (!commentHtml.isEmpty()) {
                        commentHtml += QStringLiteral("<br>");
                    }
                    commentHtml += mOrderItem.removeReason();
                }
                ui->lbComment->setVisible(!commentHtml.isEmpty());
                ui->lbComment->setText(commentHtml);
            }
            ui->lbQty1->setProperty("state", "3");
            ui->lbTimeOfDish->setProperty("state", "3");
            ui->btnDish->setProperty("state", "3");
            ui->lbTotal->setProperty("state", "3");
            pulish();
        }
    }

    if(mOrderItem.type == GOODS_TYPE_PACKAGE && mOrderItem.state == DISH_STATE_OK) {
        ui->orderDishFrame->setProperty("package", "1");
    } else {
        ui->orderDishFrame->setProperty("package", QVariant());
    }

    ui->orderDishFrame->style()->unpolish(ui->orderDishFrame);
    ui->orderDishFrame->style()->polish(ui->orderDishFrame);

    /* Widget slots are reused in parseOrder when row order changes — hide package toggle on non-package lines. */
    const bool pkgRow = mOrderItem.type == GOODS_TYPE_PACKAGE;
    if(!pkgRow) {
        QSignalBlocker b(ui->btnEditPackage);
        ui->btnEditPackage->setChecked(false);
    }

    ui->btnEditPackage->setVisible(pkgRow);
    if(pkgRow) {
        ui->btnEditPackage->setEnabled(mOrderItem.state == DISH_STATE_OK);
    }
}

void WaiterDishWidget::setPackageParentButtonChecked(bool checked)
{
    QSignalBlocker b(ui->btnEditPackage);
    ui->btnEditPackage->setChecked(checked);
}

void WaiterDishWidget::setCheckMode(bool v)
{
    if(mOrderItem.state != DISH_STATE_OK && mOrderItem.state != DISH_STATE_SET) {
        return;
    }

    ui->btnChecked->setVisible(v);
    ui->btnChecked->setChecked(v ? false : ui->btnChecked->isChecked());
}

void WaiterDishWidget::setChecked(bool v)
{
    ui->btnChecked->setChecked(v);
}

bool WaiterDishWidget::isChecked()
{
    return ui->btnChecked->isChecked();
}

bool WaiterDishWidget::event(QEvent *event)
{
    switch(event->type()) {
    case QEvent::MouseButtonRelease: {
        auto *me = static_cast<QMouseEvent *>(event);
        QWidget *hit = childAt(me->position().toPoint());
        if(hit == ui->btnEditPackage || hit == ui->btnPause || hit == ui->btnChecked) {
            break;
        }
        ui->btnDish->click();
        break;
    }

    default:
        break;
    }

    return QWidget::event(event);
}

QWidget* WaiterDishWidget::container()
{
    return ui->orderDishFrame;
}

void WaiterDishWidget::on_btnDish_clicked()
{
    if(ui->btnChecked->isVisible()) {
        return;
    }

    setFocused(true);
    updateDish(mOrderItem);
    emit focused(mOrderItem.id);
}

void WaiterDishWidget::on_btnPause_clicked()
{
    DlgStartStopHourly d(this);
    d.mDateTime = QDateTime::fromString(mOrderItem.data.value("f_play_time").toString(), FORMAT_DATETIME_TO_STR_MYSQL);
    if (d.exec() == QDialog::Accepted) {
        if (d.mOption == 0) {
            emit stopPlay();
        } else if (d.mOption == 1) {
            emit setEndDate(d.mDateTime);
        }
    }
}

void WaiterDishWidget::on_btnEditPackage_clicked()
{
    if(mOrderItem.type != GOODS_TYPE_PACKAGE || mOrderItem.state != DISH_STATE_OK) {
        QSignalBlocker b(ui->btnEditPackage);
        ui->btnEditPackage->setChecked(false);
        return;
    }

    emit packageParentToggled(mOrderItem.id, ui->btnEditPackage->isChecked());
}
