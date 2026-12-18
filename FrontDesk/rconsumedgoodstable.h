#pragma once

#include "rabstracteditorreport.h"

class RConsumedGoodsTable : public RAbstractEditorReport
{
    Q_OBJECT

public:
    explicit RConsumedGoodsTable(const QString &title, QIcon icon, const QString &editorName,
                                 QWidget *parent = nullptr);

    using RAbstractEditorReport::reportFilterValues;
    using RAbstractEditorReport::reloadReport;
};
