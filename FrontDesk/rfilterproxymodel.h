#pragma once

#include <QSet>
#include <QSortFilterProxyModel>
#include <QHash>
#include <QString>
#include <QVector>

class RFilterProxyModel : public QSortFilterProxyModel
{
    Q_OBJECT   // <-- ОБЯЗАТЕЛЬНО

public:
    explicit RFilterProxyModel(QObject *parent = nullptr);

    void setGlobalFilter(const QString &f);
    void setColumnFilter(int col, const QString &f);
    /// Restrict column to these display values (exact match, case-insensitive). Empty set → no rows. Use \a clearColumnValueFilter to drop filter.
    void setColumnValueAllowList(int col, const QSet<QString> &allowed);
    void clearColumnValueFilter(int col);
    void clearAllColumnValueFilters();
    bool hasColumnValueFilter(int col) const;
    QSet<QString> columnAllowedValues(int col) const;
    void recalcSums();
    void refreshSums();
    double sumForColumn(int col) const;
    void sort(int column, Qt::SortOrder order = Qt::AscendingOrder) override;
    QHash<int, double> columnSums;
    /// Columns whose footer shows the last visible row value (e.g. running balance), not a sum.
    QList<int> columnLast;
    QList<int> numericCols;

signals:
    void sumsChanged(const QHash<int, double>&);

protected:
    bool filterAcceptsRow(int row, const QModelIndex &parent) const override;

    bool lessThan(const QModelIndex &left, const QModelIndex &right) const override;

private:
    enum class SortMode {
        String,
        Numeric,
        DateTime
    };

    void prepareSortKeys(int column);

    QString globalFilter;
    QHash<int, QString> columnFilters;
    /// When key present: row passes iff cell text is in the set. Empty set → no row passes.
    QHash<int, QSet<QString>> columnValueAllow;

    SortMode mSortMode = SortMode::String;
    /// Source-row keys for the column currently being sorted (Numeric / DateTime).
    QVector<qint64> mSortKeys;
};
