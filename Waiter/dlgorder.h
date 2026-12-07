#ifndef DLGORDER_H
#define DLGORDER_H

#include "dlgorderbase.h"

namespace Ui {
class DlgOrder;
}

/** Classic order dialog — dlgorder.ui / Ui::DlgOrder (Go to slot works here). */
class DlgOrder : public DlgOrderBase
{
    Q_OBJECT

public:
    explicit DlgOrder(C5User *user, HallItem h, TableItem t,
                      const QVector<GoodsGroupItem*>* groups,
                      const QVector<DishAItem*>* dishes);
    ~DlgOrder() override;

private:
    Ui::DlgOrder *ui;
};

#endif // DLGORDER_H
