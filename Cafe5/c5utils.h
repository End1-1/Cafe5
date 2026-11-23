#ifndef C5UTILS_H
#define C5UTILS_H

#include <QString>
#include <QStringList>
#include <QApplication>
#include <QHostInfo>
#include <QDateTime>
#include <QCryptographicHash>
#include <QJsonDocument>
#include <QLocale>
#include <QRegularExpression>
#include <QTableWidget>
#include <QWidget>

#define hostinfo QHostInfo::localHostName().toLower()
#define str_float(value) QLocale().toDouble(value)

inline QString locale_decimal_sep();

/// Format a number for display. Fractional trailing zeros are dropped.
/// Zeros inside a thousands group stay, so 1500 is "1,500", not "1,5".
inline QString float_str_impl(double value, int decimals)
{
    if (decimals < 0) {
        decimals = 0;
    }
    QString s = QLocale().toString(value, 'f', decimals);
    const QString dec = locale_decimal_sep();
    const int decPos = dec.isEmpty() ? -1 : s.lastIndexOf(dec);
    if (decPos < 0) {
        return s;
    }
    int end = s.size();
    while (end > decPos + dec.size() && s.at(end - 1) == QLatin1Char('0')) {
        --end;
    }
    if (end <= decPos + dec.size()) {
        end = decPos;
    }
    s.truncate(end);
    return s;
}

/// Same number without a thousands separator: 1500 stays "1500".
inline QString float_plain(double value, int decimals)
{
    if (decimals < 0) {
        decimals = 0;
    }
    QString s = QString::number(value, 'f', decimals);
    const int dot = s.lastIndexOf(QLatin1Char('.'));
    if (dot < 0) {
        return s;
    }
    int end = s.size();
    while (end > dot + 1 && s.at(end - 1) == QLatin1Char('0')) {
        --end;
    }
    if (end == dot + 1) {
        --end;
    }
    s.truncate(end);
    return s;
}

#define float_str(value, f) float_str_impl((value), (f))

inline QString locale_decimal_sep()
{
#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)
    const QString dec = QLocale().decimalPoint();
#else
    const QString dec = QString(QLocale().decimalPoint());
#endif
    return dec.isEmpty() ? QStringLiteral(".") : dec;
}

inline QString locale_group_sep()
{
#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)
    return QLocale().groupSeparator();
#else
    return QString(QLocale().groupSeparator());
#endif
}

/// True when every part after the first is exactly three digits: 1,500 or 12,500,000.
inline bool amount_is_thousands_groups(const QStringList &parts)
{
    if (parts.size() < 2 || !parts.first().contains(QRegularExpression(QStringLiteral("\\d")))) {
        return false;
    }
    for (int i = 1; i < parts.size(); ++i) {
        const QString &part = parts.at(i);
        if (part.size() != 3) {
            return false;
        }
        for (const QChar c : part) {
            if (!c.isDigit()) {
                return false;
            }
        }
    }
    return true;
}

/// Parse amounts from table cells and money fields.
/// Keeps a thousands separator (1,500 / 1.500 / 15 000) and still accepts
/// 1.5, 1,50 and Armenian decimal marks as a fraction.
inline double str_table_amount(const QString &value)
{
    QString s = value.trimmed();
    if (s.isEmpty()) {
        return 0.0;
    }
    const QString dec = locale_decimal_sep();
    const QString grp = locale_group_sep();
    s.remove(QChar(0xA0));
    s.remove(QChar(0x202F));
    if (dec != QStringLiteral(" ")) {
        s.remove(QLatin1Char(' '));
    }
    if (grp != dec && grp != QStringLiteral(".") && grp != QStringLiteral(",")) {
        s.remove(QChar(0x2019));
        s.remove(QLatin1Char('\''));
        if (!grp.isEmpty()) {
            s.remove(grp);
        }
    }
    s.replace(QChar(0x2024), dec); // ․
    s.replace(QChar(0x0589), dec); // ։
    s.replace(QChar(0x055D), dec); // ՝
    const int lastComma = s.lastIndexOf(QLatin1Char(','));
    const int lastDot = s.lastIndexOf(QLatin1Char('.'));
    if (lastComma >= 0 && lastDot >= 0) {
        if (lastComma > lastDot) {
            s.remove(QLatin1Char('.'));
            s.replace(QLatin1Char(','), QLatin1Char('.'));
        } else {
            s.remove(QLatin1Char(','));
        }
    } else if (lastDot >= 0 && s.count(QLatin1Char('.')) >= 2) {
        // 1.500.000
        s.remove(QLatin1Char('.'));
    } else if (lastComma >= 0 && s.count(QLatin1Char(',')) >= 2) {
        // 1,500,000
        s.remove(QLatin1Char(','));
    } else if (lastComma >= 0 || lastDot >= 0) {
        const QChar sep = lastComma >= 0 ? QLatin1Char(',') : QLatin1Char('.');
        const bool sepIsDecimal = !dec.isEmpty() && dec == QString(sep);
        const bool sepIsGroup = !grp.isEmpty() && grp == QString(sep);
        // One dot is always a fraction: 60.000 kg is 60, 564.125 kg is 564.125.
        // Thousands stay for the group separator only: 1,000 when comma is not the decimal.
        if (sep == QLatin1Char('.') || sepIsDecimal || !sepIsGroup) {
            if (sep != QLatin1Char('.')) {
                s.replace(sep, QLatin1Char('.'));
            }
        } else if (amount_is_thousands_groups(s.split(sep))) {
            s.remove(sep);
        } else if (sep != QLatin1Char('.')) {
            s.replace(sep, QLatin1Char('.'));
        }
    }
    bool ok = false;
    const double d = QLocale::c().toDouble(s, &ok);
    return ok ? d : 0.0;
}

/// Commit in-place editor in QTableWidget before reading cell values (e.g. on Save).
inline void commit_table_edits(QTableWidget *table)
{
    if (!table) {
        return;
    }
    if (QWidget *fw = QApplication::focusWidget()) {
        if (table->isAncestorOf(fw)) {
            table->setCurrentCell(-1, -1);
        }
    }
}

/// Parse amounts formatted by MySQL \c FORMAT() as in \c money_fmt (comma thousands, '.' decimals, optional TRIM of trailing ".00").
/// Does not use the OS locale so sums match on any client locale.
inline double str_money_mysql_format(const QString &value)
{
    QString s = value.trimmed();
    s.remove(QChar(0xA0));
    s.remove(' ');
    if(s.isEmpty()) {
        return 0.0;
    }
    s.remove(',');
    bool ok = false;
    const double d = QLocale::c().toDouble(s, &ok);
    return ok ? d : 0.0;
}

#define json_str(value) QString(QJsonDocument(value).toJson(QJsonDocument::Compact))
#define str_json(value) QJsonDocument::fromJson(value.toUtf8()).object()

#define ORDER_STATE_NONE 0
#define ORDER_STATE_OPEN 1
#define ORDER_STATE_CLOSE 2
#define ORDER_STATE_VOID 3
#define ORDER_STATE_EMPTY 4
#define ORDER_STATE_PREORDER 5
#define ORDER_STATE_MOVED 6

#define DOC_STATE_SAVED 1
#define DOC_STATE_DRAFT 2

#define DOC_TYPE_STORE_INPUT 1
#define DOC_TYPE_STORE_OUTPUT 2
#define DOC_TYPE_STORE_MOVE 3
#define DOC_TYPE_STORE_COMPLECTATION 4
//#define DOC_TYPE_STORE_INVENTORY 4
#define DOC_TYPE_CASH 5
#define DOC_TYPE_COMPLECTATION 6
#define DOC_TYPE_SALARY 7
#define DOC_TYPE_DECOMPLECTATION 8
#define DOC_TYPE_SALE_INPUT 9

#define DOC_REASON_INPUT 1
#define DOC_REASON_MOVE 2
#define DOC_REASON_OUT 3
#define DOC_REASON_SALE 4
#define DOC_REASON_LOST 5
#define DOC_REASON_OVER 6
#define DOC_REASON_TRASH 7
#define DOC_REASON_COMPLECTATION 8
#define DOC_REASON_SALE_RETURN 9
#define DOC_REASON_DECOMPLECTATION 10
#define DOC_REASON_BACK_FROM_PARTNER 11

#define CARD_TYPE_DISCOUNT 1
#define CARD_TYPE_MANUAL 2
#define CARD_TYPE_COUNT_ORDER 3
#define CARD_TYPE_ACCUMULATIVE 4
#define CARD_TYPE_AUTO_DISCOUNT 5
#define CARD_TYPE_SPECIAL_DISHES 6

#define PAYOTHER_TRANSFER_TO_ROOM 1
#define PAYOTHER_COMPLIMENTARY 2
#define PAYOTHER_CL 3
#define PAYOTHER_PRIMECOST 4
#define PAYOTHER_DEBT 5
#define PAYOTHER_IDRAM 6
#define PAYOTHER_TELCELL 7

#define TRANSLATOR_MENU_DISHES 1

class C5Utils
{
public:
    C5Utils();

    QString pwd(const QString &value);
};

QString hostusername();

QString password(const QString &value);

QString columnNumberToLetter(int n);

extern C5Utils __c5utils;

#endif // C5UTILS_H
