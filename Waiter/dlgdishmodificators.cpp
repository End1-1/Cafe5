#include "dlgdishmodificators.h"
#include "ui_dlgdishmodificators.h"

#include "c5utils.h"

#include <QCheckBox>
#include <QHBoxLayout>
#include <QJsonObject>
#include <QLabel>
#include <QSet>
#include <QSpacerItem>
#include <QToolButton>

namespace {

bool isRequiredFlag(const QJsonValue &v)
{
    if (v.isBool()) {
        return v.toBool();
    }
    if (v.isDouble()) {
        return v.toInt() != 0;
    }
    if (v.isString()) {
        const QString s = v.toString().trimmed().toLower();
        return s == QStringLiteral("1") || s == QStringLiteral("true");
    }
    return false;
}

QSet<int> selectedIdsFromArray(const QJsonArray &preselected)
{
    QSet<int> ids;
    for (const QJsonValue &v : preselected) {
        if (!v.isObject()) {
            continue;
        }
        const QJsonObject o = v.toObject();
        /* Catalog leftovers keep f_required; selected list does not. */
        if (o.contains(QStringLiteral("f_required"))) {
            continue;
        }
        const int id = o.value(QStringLiteral("f_id")).toInt();
        if (id > 0) {
            ids.insert(id);
        }
    }
    return ids;
}

} // namespace

DlgDishModificators::DlgDishModificators(C5User *user, const QString &dishName,
                                         const QJsonArray &catalog, const QJsonArray &preselected,
                                         QWidget *parent)
    : C5Dialog(user, parent)
    , ui(new Ui::DlgDishModificators)
    , mCatalog(catalog)
{
    ui->setupUi(this);
    ui->lbTitle->setText(dishName.isEmpty() ? tr("Modificators") : dishName);
    mLbExtra = ui->lbExtra;
    rebuildList(preselected);
    updateOkState();
}

DlgDishModificators::~DlgDishModificators()
{
    delete ui;
}

bool DlgDishModificators::pick(C5User *user, const QString &dishName,
                               const QJsonArray &catalog, const QJsonArray &preselected,
                               QJsonArray &outSelected, QWidget *parent)
{
    if (catalog.isEmpty()) {
        return false;
    }
    DlgDishModificators dlg(user, dishName, catalog, preselected, parent);
    if (dlg.exec() != QDialog::Accepted) {
        return false;
    }
    outSelected = dlg.selectedModificators();
    return true;
}

QJsonArray DlgDishModificators::selectedModificators() const
{
    QJsonArray out;
    for (const QJsonValue &v : mCatalog) {
        if (!v.isObject()) {
            continue;
        }
        const QJsonObject o = v.toObject();
        const int id = o.value(QStringLiteral("f_id")).toInt();
        QCheckBox *cb = mChecks.value(id, nullptr);
        if (!cb || !cb->isChecked()) {
            continue;
        }
        QJsonObject sel;
        sel.insert(QStringLiteral("f_id"), id);
        sel.insert(QStringLiteral("f_name"), o.value(QStringLiteral("f_name")).toString().trimmed());
        sel.insert(QStringLiteral("f_price"), o.value(QStringLiteral("f_price")).toDouble());
        out.append(sel);
    }
    return out;
}

void DlgDishModificators::rebuildList(const QJsonArray &preselected)
{
    while (QLayoutItem *item = ui->vlOptions->takeAt(0)) {
        if (QWidget *w = item->widget()) {
            w->deleteLater();
        }
        delete item;
    }
    mChecks.clear();

    const QSet<int> preIds = selectedIdsFromArray(preselected);
    const bool hasExplicitSelection = !preIds.isEmpty();

    for (const QJsonValue &v : mCatalog) {
        if (!v.isObject()) {
            continue;
        }
        const QJsonObject o = v.toObject();
        const int id = o.value(QStringLiteral("f_id")).toInt();
        const QString name = o.value(QStringLiteral("f_name")).toString().trimmed();
        if (id <= 0 || name.isEmpty()) {
            continue;
        }
        const bool required = isRequiredFlag(o.value(QStringLiteral("f_required")));
        const double price = o.value(QStringLiteral("f_price")).toDouble();

        auto *row = new QWidget(ui->scrollContents);
        auto *hl = new QHBoxLayout(row);
        hl->setContentsMargins(4, 2, 4, 2);
        hl->setSpacing(8);

        QString label = name;
        if (required) {
            label.prepend(QStringLiteral("* "));
        }
        if (price > 0.0001) {
            label += QStringLiteral(" (+%1)").arg(float_str(price, 2));
        }
        auto *nameLbl = new QLabel(label, row);
        nameLbl->setWordWrap(true);
        hl->addWidget(nameLbl, 1);

        auto *cb = new QCheckBox(row);
        cb->setMinimumHeight(40);
        if (hasExplicitSelection) {
            cb->setChecked(preIds.contains(id));
        } else {
            cb->setChecked(required);
        }
        connect(cb, &QCheckBox::toggled, this, &DlgDishModificators::onOptionToggled);
        mChecks.insert(id, cb);
        hl->addWidget(cb, 0, Qt::AlignRight);

        ui->vlOptions->addWidget(row);
    }
    ui->vlOptions->addItem(new QSpacerItem(20, 20, QSizePolicy::Minimum, QSizePolicy::Expanding));
    onOptionToggled();
}

bool DlgDishModificators::requiredSatisfied() const
{
    for (const QJsonValue &v : mCatalog) {
        if (!v.isObject()) {
            continue;
        }
        const QJsonObject o = v.toObject();
        if (!isRequiredFlag(o.value(QStringLiteral("f_required")))) {
            continue;
        }
        const int id = o.value(QStringLiteral("f_id")).toInt();
        QCheckBox *cb = mChecks.value(id, nullptr);
        if (!cb || !cb->isChecked()) {
            return false;
        }
    }
    return true;
}

double DlgDishModificators::selectedExtra() const
{
    double sum = 0;
    for (const QJsonValue &v : mCatalog) {
        if (!v.isObject()) {
            continue;
        }
        const QJsonObject o = v.toObject();
        const int id = o.value(QStringLiteral("f_id")).toInt();
        QCheckBox *cb = mChecks.value(id, nullptr);
        if (cb && cb->isChecked()) {
            sum += o.value(QStringLiteral("f_price")).toDouble();
        }
    }
    return sum;
}

void DlgDishModificators::updateOkState()
{
    ui->btnOk->setEnabled(requiredSatisfied());
}

void DlgDishModificators::onOptionToggled()
{
    if (mLbExtra) {
        mLbExtra->setText(tr("Extra: +%1").arg(float_str(selectedExtra(), 2)));
    }
    updateOkState();
}

void DlgDishModificators::on_btnOk_clicked()
{
    if (!requiredSatisfied()) {
        return;
    }
    accept();
}

void DlgDishModificators::on_btnCancel_clicked()
{
    reject();
}
