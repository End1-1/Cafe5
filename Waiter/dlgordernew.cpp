#include "dlgordernew.h"
#include "orderui.h"
#include "ui_dlgorder.h"
#include "ui_dlgorder_new.h"
#include "orderuibind.h"

DlgOrderNew::DlgOrderNew(C5User *user, HallItem h, TableItem t,
                         const QVector<GoodsGroupItem*>* groups,
                         const QVector<DishAItem*>* dishes) :
    DlgOrderBase(user, h, t, groups, dishes),
    ui(new Ui::DlgOrderNew)
{
    ui->setupUi(this);
    bindOrderUi(DlgOrderBase::ui, ui);
    initOrderUi();
}

DlgOrderNew::~DlgOrderNew()
{
    delete ui;
}
