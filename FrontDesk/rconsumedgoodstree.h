#pragma once

#include "ntreewidget.h"

class QShowEvent;

class RConsumedGoodsTree : public NTreeWidget
{
    Q_OBJECT

public:
    explicit RConsumedGoodsTree(C5User *user, const QString &title, QIcon icon, QWidget *parent = nullptr);

    using NTreeWidget::query;
    using NTreeWidget::reportFilter;

protected:
    void showEvent(QShowEvent *event) override;

private:
    bool mInitialQueryDone = false;
};
