#include "rgoodsreport.h"
#include "ui_rgoodsreport.h"
#include "cr5goods.h"
#include "rgoodscommentsreport.h"
#include "c5grid.h"
#include <QShowEvent>
#include <QTabWidget>
#include <QToolBar>

RGoodsReport::RGoodsReport(const QString &title, QIcon icon, const QString &editorName)
    : C5Widget()
    , ui(new Ui::RGoodsReport)
{
    Q_UNUSED(editorName);
    ui->setupUi(this);
    fLabel = title;
    fIcon = icon;
    setupTabs();
    connect(ui->tabWidget, &QTabWidget::currentChanged, this, &RGoodsReport::onTabChanged);
}

RGoodsReport::~RGoodsReport()
{
    delete ui;
}

void RGoodsReport::setupTabs()
{
    mGoodsReport = new CR5Goods(this);
    ui->tabWidget->addTab(mGoodsReport, tr("All goods"));

    mCommentsReport = new RGoodsCommentsReport(tr("Goods comments"), fIcon,
                                               QStringLiteral("form_goods_comments"), this);
    ui->tabWidget->addTab(mCommentsReport, tr("Goods comments"));

    propagateUserToReports();
}

void RGoodsReport::propagateUserToReports()
{
    for(int i = 0; i < ui->tabWidget->count(); ++i) {
        auto *child = qobject_cast<C5Widget *>(ui->tabWidget->widget(i));
        if(child) {
            child->mUser = mUser;
        }
    }
}

C5Widget *RGoodsReport::activeChildWidget() const
{
    return qobject_cast<C5Widget *>(ui->tabWidget->currentWidget());
}

void RGoodsReport::ensureTabLoaded(int index)
{
    if(index < 0 || mLoadedTabIndexes.contains(index)) {
        return;
    }

    propagateUserToReports();

    QWidget *w = ui->tabWidget->widget(index);
    if(auto *report = qobject_cast<RGoodsCommentsReport *>(w)) {
        report->reloadReport();
    } else if(auto *grid = qobject_cast<C5Grid *>(w)) {
        grid->postProcess();
    } else {
        return;
    }

    mLoadedTabIndexes.insert(index);
}

void RGoodsReport::onTabChanged(int index)
{
    ensureTabLoaded(index);
    syncToolbarFromActiveReport();
}

void RGoodsReport::showEvent(QShowEvent *e)
{
    C5Widget::showEvent(e);
    propagateUserToReports();
    ensureTabLoaded(ui->tabWidget->currentIndex());
    syncToolbarFromActiveReport();
}

void RGoodsReport::postProcess()
{
    propagateUserToReports();
    ensureTabLoaded(ui->tabWidget->currentIndex());
}

void RGoodsReport::filterByGroup(int groupId)
{
    if(groupId <= 0 || !mGoodsReport) {
        return;
    }

    propagateUserToReports();
    ui->tabWidget->setCurrentIndex(0);
    mGoodsReport->setGroupFilter(groupId);
    mLoadedTabIndexes.insert(0);
    syncToolbarFromActiveReport();
}

void RGoodsReport::hotKey(const QString &key)
{
    if(C5Widget *child = activeChildWidget()) {
        child->hotKey(key);
        return;
    }

    C5Widget::hotKey(key);
}

QToolBar *RGoodsReport::toolBar()
{
    if(!fToolBar) {
        fToolBar = new QToolBar();
        fToolBar->setToolButtonStyle(Qt::ToolButtonTextUnderIcon);
    }

    syncToolbarFromActiveReport();
    return fToolBar;
}

void RGoodsReport::syncToolbarFromActiveReport()
{
    if(!fToolBar) {
        return;
    }

    fToolBar->clear();

    propagateUserToReports();

    C5Widget *child = activeChildWidget();
    if(!child) {
        return;
    }

    QToolBar *innerToolbar = child->toolBar();
    if(!innerToolbar) {
        return;
    }

    for(QAction *src : innerToolbar->actions()) {
        QAction *action = fToolBar->addAction(src->icon(), src->text());
        action->setToolTip(src->toolTip());
        action->setEnabled(src->isEnabled());
        connect(action, &QAction::triggered, src, &QAction::trigger);
    }
}
