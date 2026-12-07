#pragma once

#include "c5jsonparser.h"
#include "struct_parent.h"
#include <QTime>

struct FiscalMachine : public ParentItem
{
    int id = 0;
    QString name;
    QString ip;
    QString machinePassword;
    int port = 0;
    int defaultDept = 0;
    QString opPin;
    QString opPassword;
    bool externalPos = false;
    bool idramExternalPos = false;
    bool simpleFiscal = false;
    /** Cash payment: fiscal receipt is required and the waiter cannot switch it off. */
    bool autoFiscal = false;
    /** When true, Waiter warns if current time is outside workFrom..workTo. */
    bool workHoursEnabled = false;
    QTime workFrom;
    QTime workTo;
    QString externalPosString() const { return externalPos ? "true" : "false"; }
    QString idramExternalPosString() const { return idramExternalPos ? "true" : "false"; }

    bool hasWorkingHours() const
    {
        return workHoursEnabled && workFrom.isValid() && workTo.isValid();
    }

    /** True when working hours are enabled and now is outside the window (supports overnight). */
    bool isOutsideWorkingHours(const QTime &now = QTime::currentTime()) const
    {
        if (!hasWorkingHours()) {
            return false;
        }
        if (workFrom == workTo) {
            return false;
        }
        const bool overnight = workFrom > workTo;
        const bool inside = overnight
            ? (now >= workFrom || now <= workTo)
            : (now >= workFrom && now <= workTo);
        return !inside;
    }
};

template<>
struct JsonParser<FiscalMachine>
{
    static QTime parseTime(const QJsonValue &v)
    {
        if (v.isNull() || v.isUndefined()) {
            return {};
        }
        const QString s = v.toString().trimmed();
        if (s.isEmpty()) {
            return {};
        }
        QTime t = QTime::fromString(s, QStringLiteral("HH:mm:ss"));
        if (!t.isValid()) {
            t = QTime::fromString(s, QStringLiteral("H:mm:ss"));
        }
        if (!t.isValid()) {
            t = QTime::fromString(s, QStringLiteral("HH:mm"));
        }
        if (!t.isValid()) {
            t = QTime::fromString(s, QStringLiteral("H:mm"));
        }
        return t;
    }

    static FiscalMachine fromJson(const QJsonObject &jo)
    {
        FiscalMachine fm;
        fm.id = jo.value("f_id").toInt();
        fm.name = jo.value("f_name").toString();
        fm.ip = jo.value("f_ip").toString();
        fm.machinePassword = jo.value("f_password").toString();
        fm.port = jo.value("f_port").toInt();
        fm.defaultDept = jo.value("f_default_dept").toInt();
        fm.opPin = jo.value("f_op_pin").toString();
        fm.opPassword = jo.value("f_op_pass").toString();
        auto flagOn = [](const QJsonValue &v) {
            if (v.isNull() || v.isUndefined()) {
                return false;
            }
            if (v.isBool()) {
                return v.toBool();
            }
            if (v.isDouble()) {
                return qRound(v.toDouble()) == 1;
            }
            const QString s = v.toString().trimmed();
            return v.toInt() == 1 || s == QLatin1String("1")
                || s.compare(QLatin1String("true"), Qt::CaseInsensitive) == 0;
        };
        fm.externalPos = flagOn(jo.value("f_external_pos"));
        fm.idramExternalPos = flagOn(jo.value("f_idram_ext_pos"));
        fm.simpleFiscal = flagOn(jo.value("f_simple_fiscal"));
        fm.autoFiscal = flagOn(jo.value("f_auto_fiscal"));
        fm.workHoursEnabled = flagOn(jo.value("f_work_hours"));
        fm.workFrom = parseTime(jo.value("f_work_from"));
        fm.workTo = parseTime(jo.value("f_work_to"));
        return fm;
    }
};

extern QList<FiscalMachine> fiscalMachines;
extern FiscalMachine getFiscalMachine(int id);
