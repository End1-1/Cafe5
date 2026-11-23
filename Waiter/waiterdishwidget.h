#pragma once

#include "struct_waiter_dish.h"
#include "waiterorderitemwidget.h"

namespace Ui
{
class WaiterDishWidget;
}

class WaiterDishWidget : public WaiterOrderItemWidget
{
    Q_OBJECT

public:
    explicit WaiterDishWidget(const WaiterDish &d, bool showRemoved, QWidget *parent = nullptr);

    ~WaiterDishWidget();

    virtual void updateDish(WaiterDish value) override;

    void setDisplayContext(bool bistroMode, bool isPreorder,
                           double orderServiceFactor, double orderDiscountFactor);

    /** Empty text hides the guest group separator above the dish row. */
    void setGuestSectionHeader(const QString &title);

    void setCheckMode(bool v);

    void setChecked(bool v);

    bool isChecked();

    void pulish();

    void setPackageParentButtonChecked(bool checked);

    bool mShowRemoved;

private:
    bool mBistroMode = false;
    bool mIsPreorder = false;
    double mOrderServiceFactor = 0;
    double mOrderDiscountFactor = 0;

protected:
    virtual bool event(QEvent *event) override;

    virtual QWidget* container() override;

private slots:
    void on_btnDish_clicked();

    void on_btnPause_clicked();

    void on_btnEditPackage_clicked();

private:
    Ui::WaiterDishWidget* ui;

signals:
    void stopPlay();

    void setEndDate(QDateTime);

    void editPackage(QString);

    void packageParentToggled(const QString &waiterLineId, bool checked);
};
