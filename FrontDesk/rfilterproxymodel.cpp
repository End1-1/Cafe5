#include "RFilterProxyModel.h"
#include "c5utils.h"

static QString normalizeDecimal(QString s)
{
    s = s.trimmed();
    s.remove(' ');
    s.remove(QChar(0xA0)); // NBSP
    // US style only
    s.remove(',');  // thousand separator
    return s;
}

static bool numericMatch(QString cell, QString filter)
{
    QString cellN   = normalizeDecimal(cell);
    QString filterN = normalizeDecimal(filter).trimmed();

    if(filterN.isEmpty())
        return true;

    return cellN.contains(filterN, Qt::CaseInsensitive);
}

RFilterProxyModel::RFilterProxyModel(QObject *parent)
    : QSortFilterProxyModel(parent)
{
}

void RFilterProxyModel::setGlobalFilter(const QString &f)
{
    globalFilter = f.toLower();
    invalidateFilter();
    recalcSums();
    emit sumsChanged(columnSums);
}

void RFilterProxyModel::setColumnFilter(int col, const QString &f)
{
    columnFilters[col] = f.toLower();
    invalidateFilter();
    recalcSums();
    emit sumsChanged(columnSums);
}

void RFilterProxyModel::setColumnValueAllowList(int col, const QSet<QString> &allowed)
{
    if(allowed.isEmpty()) {
        columnValueAllow.insert(col, QSet<QString>{ });
    } else {
        columnValueAllow[col] = allowed;
    }
    invalidateFilter();
    recalcSums();
    emit sumsChanged(columnSums);
}

void RFilterProxyModel::clearColumnValueFilter(int col)
{
    columnValueAllow.remove(col);
    invalidateFilter();
    recalcSums();
    emit sumsChanged(columnSums);
}

void RFilterProxyModel::clearAllColumnValueFilters()
{
    if(columnValueAllow.isEmpty()) {
        return;
    }
    columnValueAllow.clear();
    invalidateFilter();
    recalcSums();
    emit sumsChanged(columnSums);
}

bool RFilterProxyModel::hasColumnValueFilter(int col) const
{
    return columnValueAllow.contains(col);
}

QSet<QString> RFilterProxyModel::columnAllowedValues(int col) const
{
    return columnValueAllow.value(col);
}

double RFilterProxyModel::sumForColumn(int col) const
{
    return columnSums.value(col, 0.0);
}

bool RFilterProxyModel::filterAcceptsRow(int row, const QModelIndex &parent) const
{
    const QAbstractItemModel *m = sourceModel();
    QModelIndex idx;

    // ---- Column filters ----
    for(auto it = columnFilters.begin(); it != columnFilters.end(); ++it) {
        int col = it.key();
        const QString &filter = it.value();
        idx = m->index(row, col, parent);
        QString cell = m->data(idx).toString();

        if(numericCols.contains(col)) {
            if(!numericMatch(cell, filter))
                return false;
        } else {
            if(!cell.contains(filter, Qt::CaseInsensitive))
                return false;
        }
    }

    // ---- Column value allow list (right-click header filter) ----
    for(auto it = columnValueAllow.constBegin(); it != columnValueAllow.constEnd(); ++it) {
        const int col = it.key();
        const QSet<QString> &allowed = it.value();
        idx = m->index(row, col, parent);
        const QString cell = m->data(idx).toString();
        if(allowed.isEmpty()) {
            return false;
        }
        if(!allowed.contains(cell)) {
            return false;
        }
    }

    // ---- Global filter ----
    if(!globalFilter.isEmpty()) {
        int cols = m->columnCount(parent);

        for(int c = 0; c < cols; c++) {
            idx = m->index(row, c, parent);
            QString cell = m->data(idx).toString();

            if(numericCols.contains(c)) {
                if(numericMatch(cell, globalFilter))
                    return true;
            } else {
                if(cell.contains(globalFilter, Qt::CaseInsensitive))
                    return true;
            }
        }

        return false;
    }

    return true;
}

bool RFilterProxyModel::lessThan(const QModelIndex &left, const QModelIndex &right) const
{
    int col = left.column();
    QString l = sourceModel()->data(left).toString();
    QString r = sourceModel()->data(right).toString();

    // Numeric sorting for selected columns
    if(numericCols.contains(col)) {
        QString ln = normalizeDecimal(l);
        QString rn = normalizeDecimal(r);
        bool ok1, ok2;
        double dl = ln.toDouble(&ok1);
        double dr = rn.toDouble(&ok2);

        // If both parsed → numeric compare
        if(ok1 && ok2)
            return dl < dr;

        // fallback to string
    }

    return QString::localeAwareCompare(l, r) < 0;
}

void RFilterProxyModel::refreshSums()
{
    recalcSums();
    emit sumsChanged(columnSums);
}

void RFilterProxyModel::recalcSums()
{
    int rows = rowCount();

    for(QHash<int, double>::Iterator it = columnSums.begin(); it != columnSums.end(); it++) {
        it.value() = 0;

        for(int r = 0; r < rows; r++) {
            QModelIndex idx = index(r, it.key());
            double v = str_money_mysql_format(data(idx).toString());
            it.value() += v;
        }
    }

    for(int col : columnLast) {
        double v = 0.0;
        if(rows > 0) {
            v = str_money_mysql_format(data(index(rows - 1, col)).toString());
        }
        columnSums[col] = v;
    }
}
