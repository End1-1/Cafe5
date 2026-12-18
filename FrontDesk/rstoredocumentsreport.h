#pragma once

#include "rabstracteditorreport.h"

class RStoreDocumentsReport : public RAbstractEditorReport
{
    Q_OBJECT
public:
    RStoreDocumentsReport(const QString &title, QIcon icon, const QString &editorName);

    QToolBar *toolBar() override;

private:
    void makeSelectedDrafts();

    void postSelectedDrafts();

    void processSelectedStatus(int status, const QString &progressTitle, const QString &confirmText);

    bool syncQuery(const QString &route, const QJsonObject &params, QJsonObject &response, QString &error);
};
