#pragma once

#include "c5widget.h"
#include <QHash>
#include <QJsonArray>
#include <QJsonObject>
#include <QModelIndex>
#include <QSet>
#include <QStringList>
#include <QVariant>

namespace Ui
{
class RAbstractEditorReport;
}

class RAbstractEditorTableModel;
class RFilterProxyModel;
class RAbstractEditorDialog;
class QButtonGroup;
class QTimer;
class QToolButton;

class RAbstractEditorReport : public C5Widget
{
    Q_OBJECT
public:
    explicit RAbstractEditorReport(const QString &title, QIcon icon, const QString &editorName, QWidget *parent = nullptr);

    ~RAbstractEditorReport();

    virtual QToolBar* toolBar() override;

    void hotKey(const QString &key) override;

    /** Load or refresh report data from the server. */
    void reloadReport();

    /** When true, data is not fetched in showEvent (use reloadReport / tab activation). */
    void setDeferredLoad(bool deferred);

    /** Overrides filter values (e.g. drill-down dates) regardless of the date pin. */
    void overrideFilterValues(const QJsonArray &values);

    QString mEditorName;

protected:
    virtual void showEvent(QShowEvent *e) override;

    virtual void resizeEvent(QResizeEvent *e) override;

    virtual bool eventFilter(QObject *watched, QEvent *event) override;

    virtual void newData();

    virtual void removeAction();

    void removeSelectedDocuments(const QString &route, const QStringList &ids);

    /** Unique document ids from the current table selection (column 0). */
    QStringList selectedDocumentIds() const;

    QJsonObject filterObject(const QString &name) const;

    QJsonArray reportFilterValues() const { return mFilterValues; }

    QModelIndex reportMapViewIndexToSource(const QModelIndex &viewIndex) const;

    QVariant reportSourceCellData(int sourceRow, int column, int role = Qt::DisplayRole) const;

    int reportColumnFromEnd(int offsetFromEnd) const;

    virtual void applyFilter();

    /** Opens the report filter. settingsPrefix selects the saved field values. values in, accepted values out. */
    bool editReportFilter(const QString &settingsPrefix, QJsonArray &values);

    RAbstractEditorDialog* createEditorDialog(const QString &editorName);

    void getData();

    void setFilterValue(const QString &name, const QJsonValue &value);

    void replaceFilterValues(const QJsonArray &values);

    void setViewModeFilterValue(int value);

    void checkViewModeButton(int value);

    void switchToViewMode(int mode);

    void persistCurrentFilters();

    int viewModeValue() const;

    QString filterWidgetPrefix() const;

    /** Called after content sizing and before saved widths are restored. */
    virtual void adjustDefaultColumnWidths();

    /** Called at the end of a successful getData() response. */
    virtual void afterReportDataLoaded();

    bool hasUserColumnWidth(int column) const;

    virtual QString columnVisibilityKey() const;

    virtual QString columnWidthKey() const;

    Ui::RAbstractEditorReport *ui = nullptr;

protected slots:
    virtual void on_tbl_doubleClicked(const QModelIndex &index);

    void on_leFilter_textChanged(const QString &arg1);

private:

    bool mFirstLoad = true;

    bool mDeferredLoad = false;

    QJsonArray mFilterWidget;

    QJsonArray mFilterValues;

    RAbstractEditorTableModel* mModel;

    RFilterProxyModel* mProxyModel;

    QSet<int> mReportDefaultHiddenColumns;

    QJsonObject mFooterValues;

    QButtonGroup *mViewModeGroup = nullptr;

    QString mViewModeFilterName;

    bool mUpdatingViewModeScroll = false;

    bool mAdjustingColumns = false;

    QHash<int, int> mColumnWidths;

    QString mPendingColumnWidthKey;

    QJsonObject mPendingColumnWidths;

    QTimer *mColumnWidthSaveTimer = nullptr;

    void showColumnVisibilityDialog();

    void applyColumnVisibility();

    int reportStorageViewMode() const;

    QJsonObject columnVisibilitySettings() const;

    QJsonObject columnWidthSettings() const;

    void rememberUserColumnWidth(int column, int width);

    void flushPendingColumnWidths();

    void showColumnValueFilterDialog(int column);

    void exportToExcel();

    void printStockInventoryBlank();

    void setupViewModeBar();

    void clearViewModeButtons();

    void updateViewModeScrollButtons();

    void syncViewModeScrollRange();

    void scrollViewModeBy(int delta);
};
