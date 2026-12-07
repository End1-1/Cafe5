#include "dlgorder.h"
#include "orderui.h"
#include "ui_dlgorder.h"
#include "ui_dlgorder_new.h"
#include "orderuibind.h"

DlgOrder::DlgOrder(C5User *user, HallItem h, TableItem t,
                   const QVector<GoodsGroupItem*>* groups,
                   const QVector<DishAItem*>* dishes) :
    DlgOrderBase(user, h, t, groups, dishes),
    ui(new Ui::DlgOrder)
{
    ui->setupUi(this);
    bindOrderUi(DlgOrderBase::ui, ui);
    initOrderUi();
}

DlgOrder::~DlgOrder()
{
    delete ui;
}
