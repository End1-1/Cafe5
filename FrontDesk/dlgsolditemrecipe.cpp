#include "dlgsolditemrecipe.h"
#include "ui_dlgsolditemrecipe.h"

#include <QHeaderView>
#include <QJsonArray>
#include <QJsonObject>
#include <QTableWidgetItem>

#include "c5user.h"
#include "ninterface.h"

namespace {

QTableWidgetItem *makeRecipeItem(const QString &text, Qt::Alignment align = Qt::AlignLeft | Qt::AlignVCenter)
{
    auto *item = new QTableWidgetItem(text);
    item->setFlags(item->flags() & ~Qt::ItemIsEditable);
    item->setTextAlignment(align);
    return item;
}

} // namespace

DlgSoldItemRecipe::DlgSoldItemRecipe(C5User *user,
                                     int goodsId,
                                     const QString &goodsName,
                                     QWidget *parent)
    : QDialog(parent)
    , ui(new Ui::DlgSoldItemRecipe)
    , mUser(user)
    , mGoodsId(goodsId)
    , mGoodsName(goodsName)
{
    ui->setupUi(this);
    setWindowTitle(tr("Recipe") + QStringLiteral(": ") + mGoodsName);
    setWindowModality(Qt::NonModal);
    setAttribute(Qt::WA_DeleteOnClose);

    ui->tbl->horizontalHeader()->setSectionResizeMode(0, QHeaderView::Stretch);
    ui->tbl->horizontalHeader()->setSectionResizeMode(1, QHeaderView::ResizeToContents);
    ui->tbl->horizontalHeader()->setSectionResizeMode(2, QHeaderView::ResizeToContents);
    ui->tbl->horizontalHeader()->setSectionResizeMode(3, QHeaderView::ResizeToContents);
    ui->tbl->horizontalHeader()->setSectionResizeMode(4, QHeaderView::ResizeToContents);

    connect(ui->buttonBox, &QDialogButtonBox::rejected, this, &QDialog::reject);

    loadData();
}

DlgSoldItemRecipe::~DlgSoldItemRecipe()
{
    delete ui;
}

void DlgSoldItemRecipe::loadData()
{
    ui->lbHeader->setText(tr("Loading..."));
    ui->lbSummary->clear();
    ui->tbl->setRowCount(0);

    NInterface::query1(QStringLiteral("/engine/v2/officen/editors/recipe"),
                       mUser->mSessionKey,
                       this,
                       {
                           {QStringLiteral("editor"), QStringLiteral("form_sold_items")},
                           {QStringLiteral("goods_id"), mGoodsId},
                       },
                       [this](const QJsonObject &jo) { fillTable(jo); });
}

void DlgSoldItemRecipe::fillTable(const QJsonObject &response)
{
    const QString title = response.value(QStringLiteral("title")).toString();
    if (!title.isEmpty()) {
        setWindowTitle(title);
    }

    const QString name = response.value(QStringLiteral("goods_name")).toString(mGoodsName);
    ui->lbHeader->setText(name);
    ui->lbSummary->setText(tr("Catalog cost: %1, recipe total: %2, output qty: %3, cost per unit: %4")
                               .arg(response.value(QStringLiteral("catalog_cost")).toString(),
                                    response.value(QStringLiteral("recipe_total")).toString(),
                                    response.value(QStringLiteral("complect_out")).toString(),
                                    response.value(QStringLiteral("cost_per_unit")).toString()));

    const QJsonArray rows = response.value(QStringLiteral("rows")).toArray();
    ui->tbl->setRowCount(rows.size());
    for (int r = 0; r < rows.size(); ++r) {
        const QJsonObject row = rows.at(r).toObject();
        ui->tbl->setItem(r, 0, makeRecipeItem(row.value(QStringLiteral("f_name")).toString()));
        ui->tbl->setItem(r, 1, makeRecipeItem(row.value(QStringLiteral("f_unit")).toString()));
        ui->tbl->setItem(r, 2, makeRecipeItem(row.value(QStringLiteral("f_qty")).toString(),
                                        Qt::AlignRight | Qt::AlignVCenter));
        ui->tbl->setItem(r, 3, makeRecipeItem(row.value(QStringLiteral("f_price")).toString(),
                                        Qt::AlignRight | Qt::AlignVCenter));
        ui->tbl->setItem(r, 4, makeRecipeItem(row.value(QStringLiteral("f_total")).toString(),
                                        Qt::AlignRight | Qt::AlignVCenter));
    }

    if (rows.isEmpty()) {
        ui->lbSummary->setText(tr("No recipe / complectation for this item"));
    }
}
