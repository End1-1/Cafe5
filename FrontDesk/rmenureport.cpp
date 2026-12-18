#include "rmenureport.h"
#include "ui_rmenureport.h"
#include "rmenureviewreport.h"
#include "rmenunamesreport.h"
#include <QShowEvent>
#include <QTabWidget>
#include <QToolBar>

RMenuReport::RMenuReport(C5User *user, const QString &title, QIcon icon)
    : C5Widget()
    , ui(new Ui::RMenuReport)
{
    ui->setupUi(this);
    mUser = user;
    fLabel = title;
    fIcon = icon;
    setupTabs();
    connect(ui->tabWidget, &QTabWidget::currentChanged, this, &RMenuReport::onTabChanged);
}

RMenuReport::~RMenuReport()
{
    delete ui;
}

void RMenuReport::setupTabs()
{
    mMenuReview = new RMenuReviewReport(mUser, tr("Menu review"), fIcon, this);
    ui->tabWidget->addTab(mMenuReview, tr("Menu review"));

    mMenuNames = new RMenuNamesReport(tr("Menu names"), fIcon, QStringLiteral("form_menu_names"), this);
    ui->tabWidget->addTab(mMenuNames, tr("Menu names"));

    propagateUserToReports();
}

void RMenuReport::propagateUserToReports()
{
    for(int i = 0; i < ui->tabWidget->count(); ++i) {
        auto *child = qobject_cast<C5Widget *>(ui->tabWidget->widget(i));
        if(child) {
            child->mUser = mUser;
        }
    }
}

C5Widget *RMenuReport::activeChildWidget() const
{
    return qobject_cast<C5Widget *>(ui->tabWidget->currentWidget());
}

void RMenuReport::ensureTabLoaded(int index)
{
    if(index < 0 || mLoadedTabIndexes.contains(index)) {
        return;
    }

    propagateUserToReports();

    QWidget *w = ui->tabWidget->widget(index);
    if(auto *names = qobject_cast<RMenuNamesReport *>(w)) {
        names->reloadReport();
    } else if(!qobject_cast<RMenuReviewReport *>(w)) {
        return;
    }

    mLoadedTabIndexes.insert(index);
}

void RMenuReport::onTabChanged(int index)
{
    ensureTabLoaded(index);
    syncToolbarFromActiveReport();
}

void RMenuReport::showEvent(QShowEvent *e)
{
    C5Widget::showEvent(e);
    propagateUserToReports();
    ensureTabLoaded(ui->tabWidget->currentIndex());
    syncToolbarFromActiveReport();
}

void RMenuReport::hotKey(const QString &key)
{
    if(C5Widget *child = activeChildWidget()) {
        child->hotKey(key);
        return;
    }

    C5Widget::hotKey(key);
}

QToolBar *RMenuReport::toolBar()
{
    if(!fToolBar) {
        fToolBar = new QToolBar();
        fToolBar->setToolButtonStyle(Qt::ToolButtonTextUnderIcon);
    }

    syncToolbarFromActiveReport();
    return fToolBar;
}

void RMenuReport::syncToolbarFromActiveReport()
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
