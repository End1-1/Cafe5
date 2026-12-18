#include "RFilterProxyModel.h"
#include "c5utils.h"

#include <QAbstractItemModel>
#include <QtGlobal>
#include <cmath>
#include <cstring>
#include <limits>

static QString normalizeDecimal(QString s)
{
    s = s.trimmed();
    s.remove(' ');
    s.remove(QChar(0xA0)); // NBSP
    // US style only
    s.remove(',');  // thousand separator
    return s;
}

static inline bool isDigitU(ushort c)
{
    return c >= '0' && c <= '9';
}

static inline int twoDigits(const QChar *p)
{
    return (p[0].unicode() - '0') * 10 + (p[1].unicode() - '0');
}

static inline int fourDigits(const QChar *p)
{
    return (p[0].unicode() - '0') * 1000
           + (p[1].unicode() - '0') * 100
           + (p[2].unicode() - '0') * 10
           + (p[3].unicode() - '0');
}

/// Fast key for display dates (date_fmt / FORMAT_*). Returns false if not a known date shape.
static bool dateTimeSortKey(const QString &text, qint64 *out)
{
    const int n = text.size();
    if(n < 10) {
        return false;
    }
    const QChar *p = text.constData();

    int y = 0, m = 0, d = 0, hh = 0, mi = 0, se = 0;

    // dd/MM/yyyy[ HH:mm[:ss]]
    if(p[2] == '/' && p[5] == '/'
       && isDigitU(p[0].unicode()) && isDigitU(p[1].unicode())
       && isDigitU(p[3].unicode()) && isDigitU(p[4].unicode())
       && isDigitU(p[6].unicode()) && isDigitU(p[7].unicode())
       && isDigitU(p[8].unicode()) && isDigitU(p[9].unicode())) {
        d = twoDigits(p);
        m = twoDigits(p + 3);
        y = fourDigits(p + 6);
        if(n == 10) {
            // date only
        } else if(n >= 16 && p[10] == ' '
                  && isDigitU(p[11].unicode()) && isDigitU(p[12].unicode())
                  && p[13] == ':'
                  && isDigitU(p[14].unicode()) && isDigitU(p[15].unicode())) {
            hh = twoDigits(p + 11);
            mi = twoDigits(p + 14);
            if(n == 19 && p[16] == ':'
               && isDigitU(p[17].unicode()) && isDigitU(p[18].unicode())) {
                se = twoDigits(p + 17);
            } else if(n != 16) {
                return false;
            }
        } else {
            return false;
        }
    }
    // yyyy-MM-dd[ HH:mm[:ss]]
    else if(p[4] == '-' && p[7] == '-'
            && isDigitU(p[0].unicode()) && isDigitU(p[1].unicode())
            && isDigitU(p[2].unicode()) && isDigitU(p[3].unicode())
            && isDigitU(p[5].unicode()) && isDigitU(p[6].unicode())
            && isDigitU(p[8].unicode()) && isDigitU(p[9].unicode())) {
        y = fourDigits(p);
        m = twoDigits(p + 5);
        d = twoDigits(p + 8);
        if(n == 10) {
            // date only
        } else if(n >= 16 && p[10] == ' '
                  && isDigitU(p[11].unicode()) && isDigitU(p[12].unicode())
                  && p[13] == ':'
                  && isDigitU(p[14].unicode()) && isDigitU(p[15].unicode())) {
            hh = twoDigits(p + 11);
            mi = twoDigits(p + 14);
            if(n == 19 && p[16] == ':'
               && isDigitU(p[17].unicode()) && isDigitU(p[18].unicode())) {
                se = twoDigits(p + 17);
            } else if(n != 16) {
                return false;
            }
        } else {
            return false;
        }
    } else {
        return false;
    }

    if(y < 1000 || y > 9999 || m < 1 || m > 12 || d < 1 || d > 31
       || hh > 23 || mi > 59 || se > 59) {
        return false;
    }

    // yyyyMMddHHmmss — comparable as integer
    *out = (((((qint64(y) * 100 + m) * 100 + d) * 100 + hh) * 100 + mi) * 100 + se);
    return true;
}

static bool numericMatch(QString cell, QString filter)
{
    QString cellN   = normalizeDecimal(cell);
    QString filterN = normalizeDecimal(filter).trimmed();

    if(filterN.isEmpty())
        return true;

    return cellN.contains(filterN, Qt::CaseInsensitive);
}

/// Pack double into sortable qint64 (total order for finite values; NaN last).
static qint64 packDoubleKey(double v)
{
    if(std::isnan(v)) {
        return std::numeric_limits<qint64>::max();
    }
    quint64 bits = 0;
    static_assert(sizeof(double) == sizeof(quint64), "unexpected double size");
    memcpy(&bits, &v, sizeof(bits));
    if(bits & (quint64(1) << 63)) {
        bits = ~bits;
    } else {
        bits |= (quint64(1) << 63);
    }
    return qint64(bits);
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
        QSet<QString> normalized;
        normalized.reserve(allowed.size());
        for(const QString &s : allowed) {
            normalized.insert(s.toLower());
        }
        columnValueAllow[col] = normalized;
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

void RFilterProxyModel::prepareSortKeys(int column)
{
    mSortMode = SortMode::String;
    mSortKeys.clear();

    const QAbstractItemModel *m = sourceModel();
    if(!m || column < 0 || column >= m->columnCount()) {
        return;
    }

    const int rows = m->rowCount();
    if(rows <= 0) {
        return;
    }

    if(numericCols.contains(column)) {
        mSortMode = SortMode::Numeric;
        mSortKeys.resize(rows);
        for(int r = 0; r < rows; ++r) {
            const QString cell = m->data(m->index(r, column)).toString();
            const QString n = normalizeDecimal(cell);
            bool ok = false;
            const double v = n.toDouble(&ok);
            mSortKeys[r] = ok ? packDoubleKey(v) : std::numeric_limits<qint64>::max();
        }
        return;
    }

    // Probe a few non-empty cells: only treat as date column if they all parse.
    int probed = 0;
    int parsed = 0;
    for(int r = 0; r < rows && probed < 32; ++r) {
        const QString cell = m->data(m->index(r, column)).toString();
        if(cell.isEmpty()) {
            continue;
        }
        ++probed;
        qint64 key = 0;
        if(dateTimeSortKey(cell, &key)) {
            ++parsed;
        }
    }
    if(probed == 0 || parsed != probed) {
        return;
    }

    mSortMode = SortMode::DateTime;
    mSortKeys.resize(rows);
    for(int r = 0; r < rows; ++r) {
        const QString cell = m->data(m->index(r, column)).toString();
        qint64 key = 0;
        if(!dateTimeSortKey(cell, &key)) {
            key = 0; // empty / unexpected → earliest
        }
        mSortKeys[r] = key;
    }
}

void RFilterProxyModel::sort(int column, Qt::SortOrder order)
{
    prepareSortKeys(column);
    QSortFilterProxyModel::sort(column, order);
    mSortMode = SortMode::String;
    mSortKeys.clear();
    mSortKeys.squeeze();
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
    // Exact equality, case-insensitive (not substring / contains).
    for(auto it = columnValueAllow.constBegin(); it != columnValueAllow.constEnd(); ++it) {
        const int col = it.key();
        const QSet<QString> &allowed = it.value();
        idx = m->index(row, col, parent);
        const QString cell = m->data(idx).toString();
        if(allowed.isEmpty()) {
            return false;
        }
        if(!allowed.contains(cell.toLower())) {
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
    if(mSortMode != SortMode::String && !mSortKeys.isEmpty()) {
        const int lr = left.row();
        const int rr = right.row();
        if(lr >= 0 && rr >= 0 && lr < mSortKeys.size() && rr < mSortKeys.size()) {
            return mSortKeys.at(lr) < mSortKeys.at(rr);
        }
    }

    const QString l = sourceModel()->data(left).toString();
    const QString r = sourceModel()->data(right).toString();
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
