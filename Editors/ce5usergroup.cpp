#include "ce5usergroup.h"
#include <QJsonDocument>
#include <QJsonObject>
#include <QTime>
#include "c5message.h"
#include "ui_ce5usergroup.h"

namespace {

QString timeEditToHm(const QTimeEdit *te)
{
    return te->time().toString(QStringLiteral("HH:mm"));
}

void setTimeEditFromHm(QTimeEdit *te, const QString &hm, const QTime &fallback)
{
    const QTime t = QTime::fromString(hm.trimmed(), QStringLiteral("HH:mm"));
    te->setTime(t.isValid() ? t : fallback);
}

QJsonObject salaryFieldsToJson(const Ui::CE5UserGroup *ui)
{
    QJsonObject jo;
    jo.insert(QStringLiteral("f_fixed"), ui->leFixed->getDouble());
    jo.insert(QStringLiteral("f_min"), ui->leMin->getDouble());
    jo.insert(QStringLiteral("f_max"), ui->leMax->getDouble());
    jo.insert(QStringLiteral("f_dep"), ui->leValDep->getInteger());
    // Empty field → -1 (skip disabled). Positive value is deducted from sales before %.
    const QString skipText = ui->leSkipAmount->text().trimmed();
    jo.insert(QStringLiteral("f_skip_amount"),
              skipText.isEmpty() ? -1.0 : ui->leSkipAmount->getDouble());
    jo.insert(QStringLiteral("f_count_working_time"), ui->chCountWorkingTime->isChecked());
    jo.insert(QStringLiteral("f_work_start_time"), timeEditToHm(ui->teWorkStartTime));
    jo.insert(QStringLiteral("f_work_end_time"), timeEditToHm(ui->teWorkEndTime));
    jo.insert(QStringLiteral("f_fine_per_minute"), ui->leFinePerMinute->getDouble());
    jo.insert(QStringLiteral("f_maximum_fine_minutes"), ui->leMaximumFineMinutes->getInteger());
    return jo;
}

void applySalaryJsonToFields(const QJsonObject &jo, Ui::CE5UserGroup *ui)
{
    ui->leFixed->setDouble(jo.value(QStringLiteral("f_fixed")).toDouble());
    ui->leMin->setDouble(jo.value(QStringLiteral("f_min")).toDouble());
    ui->leMax->setDouble(jo.value(QStringLiteral("f_max")).toDouble());
    ui->leValDep->setInteger(jo.value(QStringLiteral("f_dep")).toInt());
    {
        const QJsonValue skipVal = jo.value(QStringLiteral("f_skip_amount"));
        const double skip = (skipVal.isUndefined() || skipVal.isNull())
                                ? -1.0
                                : skipVal.toDouble();
        if (skip < 0.0) {
            ui->leSkipAmount->clear();
        } else {
            ui->leSkipAmount->setDouble(skip);
        }
    }
    ui->chCountWorkingTime->setChecked(jo.value(QStringLiteral("f_count_working_time")).toBool());
    setTimeEditFromHm(ui->teWorkStartTime,
                      jo.value(QStringLiteral("f_work_start_time")).toString(),
                      QTime(9, 0));
    setTimeEditFromHm(ui->teWorkEndTime,
                      jo.value(QStringLiteral("f_work_end_time")).toString(),
                      QTime(18, 0));
    ui->leFinePerMinute->setDouble(jo.value(QStringLiteral("f_fine_per_minute")).toDouble());
    ui->leMaximumFineMinutes->setInteger(jo.value(QStringLiteral("f_maximum_fine_minutes")).toInt());
}

} // namespace

CE5UserGroup::CE5UserGroup(QWidget *parent) :
    CE5Editor(parent),
    ui(new Ui::CE5UserGroup)
{
    ui->setupUi(this);
}

CE5UserGroup::~CE5UserGroup()
{
    delete ui;
}

void CE5UserGroup::clear()
{
    CE5Editor::clear();
    ui->leFixed->clear();
    ui->leMin->clear();
    ui->leMax->clear();
    ui->leValDep->clear();
    ui->leSkipAmount->clear();
    ui->chCountWorkingTime->setChecked(false);
    ui->teWorkStartTime->setTime(QTime(9, 0));
    ui->teWorkEndTime->setTime(QTime(18, 0));
    ui->leFinePerMinute->clear();
    ui->leMaximumFineMinutes->clear();
}

void CE5UserGroup::setId(int id)
{
    CE5Editor::setId(id);
    QJsonObject jo = QJsonDocument::fromJson(ui->teData->toPlainText().toUtf8()).object();
    applySalaryJsonToFields(jo, ui);
}

bool CE5UserGroup::save(QString &err, QList<QMap<QString, QVariant> > &data)
{
    QJsonObject jo = QJsonDocument::fromJson(ui->teData->toPlainText().toUtf8()).object();
    const QJsonObject salary = salaryFieldsToJson(ui);
    for (auto it = salary.begin(); it != salary.end(); ++it) {
        jo.insert(it.key(), it.value());
    }
    ui->teData->setPlainText(QString::fromUtf8(
        QJsonDocument(jo).toJson(QJsonDocument::Compact)));

    if (!CE5Editor::save(err, data)) {
        C5Message::error(err);
        return false;
    }
    return true;
}
