#include "rconsumedgoodstable.h"

RConsumedGoodsTable::RConsumedGoodsTable(const QString &title, QIcon icon, const QString &editorName,
                                         QWidget *parent)
    : RAbstractEditorReport(title, icon, editorName, parent)
{
    setDeferredLoad(true);
}
