#ifndef DLGORDERNEW_H
#define DLGORDERNEW_H

#include "dlgorderbase.h"

namespace Ui {
class DlgOrderNew;
}

/** New-look order dialog — dlgorder_new.ui / Ui::DlgOrderNew (Go to slot works here). */
class DlgOrderNew : public DlgOrderBase
{
    Q_OBJECT

public:
    explicit DlgOrderNew(C5User *user, HallItem h, TableItem t,
                         const QVector<GoodsGroupItem*>* groups,
                         const QVector<DishAItem*>* dishes);
    ~DlgOrderNew() override;

private:
    Ui::DlgOrderNew *ui;
};

#endif // DLGORDERNEW_H
