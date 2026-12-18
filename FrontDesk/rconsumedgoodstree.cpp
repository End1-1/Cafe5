#include "rconsumedgoodstree.h"

#include "c5config.h"
#include "c5mainwindow.h"

#include <QShowEvent>
#include <QTreeView>

RConsumedGoodsTree::RConsumedGoodsTree(C5User *user, const QString &title, QIcon icon, QWidget *parent)
    : NTreeWidget(user, QStringLiteral("/engine/v2/reports/consumed-dishes/get"), parent)
{
    fLabel = title;
    fIcon = icon;
    mMainWindow = __mainWindow;
    mHost = __c5config.dbParams().at(1);
    initParams({});

    if (auto *tree = findChild<QTreeView *>(QStringLiteral("mTreeView"))) {
        tree->setAlternatingRowColors(true);
        tree->setUniformRowHeights(true);
        tree->setSortingEnabled(false);
    }
}

void RConsumedGoodsTree::showEvent(QShowEvent *event)
{
    NTreeWidget::showEvent(event);
    if (!mInitialQueryDone) {
        mInitialQueryDone = true;
        query();
    }
}
