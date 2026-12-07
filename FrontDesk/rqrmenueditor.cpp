#include "rqrmenueditor.h"
#include "ui_rqrmenueditor.h"
#include "c5message.h"
#include "c5user.h"
#include "c5editor.h"
#include "c5selector.h"
#include "ce5goods.h"
#include "dlgqrmenuphoto.h"
#include "ninterface.h"
#include "c5lineedit.h"
#include <QMenu>
#include <QHBoxLayout>
#include <QVBoxLayout>
#include <QLabel>
#include <QCheckBox>
#include <QSpinBox>
#include <QIntValidator>
#include <QPushButton>
#include <QComboBox>
#include <QTableWidgetItem>
#include <QHeaderView>
#include <QAbstractItemView>
#include <QJsonObject>
#include <QJsonArray>
#include <QJsonValue>
#include <QSignalBlocker>
#include <QSharedPointer>
#include <QPointer>
#include <QLineEdit>
#include <QFileDialog>
#include <QDialog>
#include <QBuffer>
#include <QImage>
#include <QPixmap>
#include <QSize>
#include <QSet>
#include <QInputDialog>
#include <QVector>
#include <QPair>
#include <algorithm>
#include <functional>
#include <memory>

namespace {
constexpr int kRoleGroupId = Qt::UserRole;
constexpr int kRoleDishId = Qt::UserRole;
constexpr int kRolePrice = Qt::UserRole + 1;
constexpr int kRoleDishGroupId = Qt::UserRole + 2;
constexpr int kRoleQrId = Qt::UserRole;
constexpr int kRolePublishedDishId = Qt::UserRole + 1;
constexpr int kRoleBlockItemQrId = Qt::UserRole + 3;
constexpr int kRoleBlockItemDishId = Qt::UserRole + 4;

/** Sort block items by f_queue, then f_id. QJsonArray is not std::sortable on MSVC. */
QVector<QJsonObject> sortedBlockItems(const QJsonArray &items)
{
    QVector<QJsonObject> out;
    out.reserve(items.size());
    for (const QJsonValue &v : items) {
        out.append(v.toObject());
    }
    std::sort(out.begin(), out.end(), [](const QJsonObject &a, const QJsonObject &b) {
        const int qa = a.value(QStringLiteral("f_queue")).toVariant().toInt();
        const int qb = b.value(QStringLiteral("f_queue")).toVariant().toInt();
        if (qa != qb) {
            return qa < qb;
        }
        return a.value(QStringLiteral("f_id")).toVariant().toInt()
            < b.value(QStringLiteral("f_id")).toVariant().toInt();
    });
    return out;
}

/** mysqli JSON often sends decimals as strings; QJsonValue::toDouble() then returns 0. */
double jsonPrice(const QJsonValue &v)
{
    if (v.isDouble()) {
        return v.toDouble();
    }
    if (v.isString()) {
        return v.toString().toDouble();
    }
    if (v.isObject() || v.isArray() || v.isBool() || v.isNull() || v.isUndefined()) {
        return 0.0;
    }
    return v.toVariant().toDouble();
}

QTableWidgetItem *textItem(const QString &text)
{
    return new QTableWidgetItem(text);
}

/** Numeric DisplayRole so column sort is numeric, not lexicographic. */
QTableWidgetItem *numberItem(double value, int decimals = 0)
{
    auto *item = new QTableWidgetItem;
    if (decimals <= 0) {
        item->setData(Qt::DisplayRole, qRound(value));
    } else {
        item->setData(Qt::DisplayRole, value);
    }
    item->setTextAlignment(Qt::AlignRight | Qt::AlignVCenter);
    return item;
}

/** Price cell: [a] [sep] [b]. dual → a/b; range → a–b; fixed → only a. C5LineEdit + int validator. */
void configureBlockItemPriceEditor(QWidget *wrap, const QString &mode, const QString &kind)
{
    if (!wrap) {
        return;
    }
    auto *leA = wrap->findChild<C5LineEdit *>(QStringLiteral("priceA"));
    auto *leB = wrap->findChild<C5LineEdit *>(QStringLiteral("priceB"));
    auto *sep = wrap->findChild<QLabel *>(QStringLiteral("priceSep"));
    if (!leA || !leB || !sep) {
        return;
    }
    const bool dual = (mode == QLatin1String("dual"));
    const bool range = (mode == QLatin1String("range"));
    const bool two = dual || range;
    const bool editable = (mode == QLatin1String("fixed") || two || kind == QLatin1String("price"));
    sep->setText(dual ? QStringLiteral("/") : QStringLiteral("–"));
    sep->setVisible(two);
    leB->setVisible(two);
    leA->setEnabled(editable);
    leA->setReadOnly(!editable);
    leB->setEnabled(editable && two);
    leB->setReadOnly(!(editable && two));
}

C5LineEdit *makePriceLineEdit(QWidget *parent, const QString &objectName, int itemId, double value)
{
    auto *le = new C5LineEdit(parent);
    le->setObjectName(objectName);
    le->setAlignment(Qt::AlignRight | Qt::AlignVCenter);
    le->setMaximumWidth(78);
    le->fDecimalPlaces = 0;
    le->setValidator(new QIntValidator(0, 99999999, le));
    if (value > 0) {
        le->setInteger(qRound(value));
    } else {
        le->clear();
    }
    le->setProperty("itemId", itemId);
    le->setPlaceholderText(QStringLiteral("0"));
    return le;
}

QWidget *makeBlockItemPriceEditor(QWidget *parent, int itemId, const QString &mode, const QString &kind,
                                  double priceA, double priceB,
                                  const std::function<void()> &onEditFinished)
{
    auto *wrap = new QWidget(parent);
    auto *lay = new QHBoxLayout(wrap);
    lay->setContentsMargins(0, 0, 0, 0);
    lay->setSpacing(2);
    auto *leA = makePriceLineEdit(wrap, QStringLiteral("priceA"), itemId, priceA);
    auto *sep = new QLabel(wrap);
    sep->setObjectName(QStringLiteral("priceSep"));
    sep->setAlignment(Qt::AlignCenter);
    auto *leB = makePriceLineEdit(wrap, QStringLiteral("priceB"), itemId, priceB);
    lay->addWidget(leA);
    lay->addWidget(sep);
    lay->addWidget(leB);
    configureBlockItemPriceEditor(wrap, mode, kind);
    QObject::connect(leA, &C5LineEdit::editingFinished, wrap, [onEditFinished]() { onEditFinished(); });
    QObject::connect(leB, &C5LineEdit::editingFinished, wrap, [onEditFinished]() { onEditFinished(); });
    return wrap;
}

void readBlockItemPriceEditor(QWidget *wrap, double *priceA, double *priceB)
{
    if (!wrap) {
        return;
    }
    auto *leA = wrap->findChild<C5LineEdit *>(QStringLiteral("priceA"));
    auto *leB = wrap->findChild<C5LineEdit *>(QStringLiteral("priceB"));
    if (priceA && leA) {
        *priceA = leA->getDouble();
    }
    if (priceB && leB) {
        *priceB = leB->getDouble();
    }
}

QTableWidgetItem *intItem(int value)
{
    auto *item = new QTableWidgetItem;
    item->setData(Qt::DisplayRole, value);
    item->setTextAlignment(Qt::AlignRight | Qt::AlignVCenter);
    return item;
}
}

RQrMenuEditor::RQrMenuEditor(C5User *user, const QString &label, QIcon icon, QWidget *parent)
    : C5Widget(parent)
    , ui(new Ui::RQrMenuEditor)
    , mUser(user)
{
    Q_UNUSED(icon)
    fLabel = label;
    buildUi();
    reloadAll();
}

RQrMenuEditor::~RQrMenuEditor()
{
    delete ui;
}

void RQrMenuEditor::buildUi()
{
    ui->setupUi(this);
    connect(ui->cbMenu, QOverload<int>::of(&QComboBox::currentIndexChanged), this, &RQrMenuEditor::onMenuChanged);
    connect(ui->btnRefresh, &QPushButton::clicked, this, &RQrMenuEditor::reloadAll);
    connect(ui->btnNewGoods, &QPushButton::clicked, this, &RQrMenuEditor::createNewGoods);
    connect(ui->btnAdd, &QPushButton::clicked, this, &RQrMenuEditor::addSelected);
    connect(ui->btnRemove, &QPushButton::clicked, this, &RQrMenuEditor::removeSelected);
    connect(ui->btnChangePhoto, &QPushButton::clicked, this, &RQrMenuEditor::viewPhoto);
    connect(ui->btnViewPhoto, &QPushButton::clicked, this, &RQrMenuEditor::viewPhoto);
    connect(ui->btnClearPhoto, &QPushButton::clicked, this, &RQrMenuEditor::clearPhoto);

    ui->tblSource->setHorizontalHeaderLabels({
        tr("Group"), tr("Name"), tr("Price")
    });
    ui->tblSource->verticalHeader()->setVisible(true);
    ui->tblSource->verticalHeader()->setDefaultAlignment(Qt::AlignCenter);
    ui->tblSource->verticalHeader()->setSectionResizeMode(QHeaderView::ResizeToContents);
    ui->tblSource->setEditTriggers(QAbstractItemView::NoEditTriggers);
    ui->tblSource->horizontalHeader()->setSectionResizeMode(0, QHeaderView::ResizeToContents);
    ui->tblSource->horizontalHeader()->setSectionResizeMode(1, QHeaderView::Stretch);
    ui->tblSource->horizontalHeader()->setSectionResizeMode(2, QHeaderView::ResizeToContents);
    ui->tblSource->horizontalHeader()->setSectionsClickable(true);
    ui->tblSource->setSortingEnabled(true);

    ui->tblPublished->setHorizontalHeaderLabels({
        tr("#"), tr("Menu"), tr("Group"), tr("Name"), tr("Price"), tr("Img")
    });
    ui->tblPublished->verticalHeader()->setVisible(true);
    ui->tblPublished->verticalHeader()->setDefaultAlignment(Qt::AlignCenter);
    ui->tblPublished->verticalHeader()->setSectionResizeMode(QHeaderView::ResizeToContents);
    ui->tblPublished->setEditTriggers(QAbstractItemView::NoEditTriggers);
    ui->tblPublished->horizontalHeader()->setSectionResizeMode(0, QHeaderView::ResizeToContents);
    ui->tblPublished->horizontalHeader()->setSectionResizeMode(1, QHeaderView::ResizeToContents);
    ui->tblPublished->horizontalHeader()->setSectionResizeMode(2, QHeaderView::ResizeToContents);
    ui->tblPublished->horizontalHeader()->setSectionResizeMode(3, QHeaderView::Stretch);
    ui->tblPublished->horizontalHeader()->setSectionResizeMode(4, QHeaderView::ResizeToContents);
    ui->tblPublished->horizontalHeader()->setSectionResizeMode(5, QHeaderView::ResizeToContents);
    ui->tblPublished->horizontalHeader()->setSectionsClickable(true);
    ui->tblPublished->setSortingEnabled(true);
    connect(ui->tblPublished, &QTableWidget::itemSelectionChanged, this, &RQrMenuEditor::onPublishedSelectionChanged);
    connect(ui->tblPublished, &QTableWidget::cellDoubleClicked, this, &RQrMenuEditor::onPublishedCellDoubleClicked);
    ui->tblPublished->setContextMenuPolicy(Qt::CustomContextMenu);
    connect(ui->tblPublished, &QTableWidget::customContextMenuRequested, this, &RQrMenuEditor::onPublishedContextMenu);

    connect(ui->cbSourceGroup, QOverload<int>::of(&QComboBox::currentIndexChanged),
            this, &RQrMenuEditor::onSourceGroupFilterChanged);
    connect(ui->cbPublishedGroup, QOverload<int>::of(&QComboBox::currentIndexChanged),
            this, &RQrMenuEditor::onPublishedGroupFilterChanged);
    connect(ui->leSourceSearch, &QLineEdit::textChanged, this, &RQrMenuEditor::onSourceSearchChanged);
    connect(ui->lePublishedSearch, &QLineEdit::textChanged, this, &RQrMenuEditor::onPublishedSearchChanged);

    ui->tblSections->setHorizontalHeaderLabels({
        tr("#"), tr("Name HY"), tr("Name RU"), tr("Name EN"), tr("Order"),
        tr("Show"), tr("Show in menu")
    });
    ui->tblSections->verticalHeader()->setVisible(true);
    ui->tblSections->setEditTriggers(QAbstractItemView::NoEditTriggers);
    ui->tblSections->horizontalHeader()->setSectionResizeMode(0, QHeaderView::ResizeToContents);
    ui->tblSections->horizontalHeader()->setSectionResizeMode(1, QHeaderView::Stretch);
    ui->tblSections->horizontalHeader()->setSectionResizeMode(2, QHeaderView::Stretch);
    ui->tblSections->horizontalHeader()->setSectionResizeMode(3, QHeaderView::Stretch);
    ui->tblSections->horizontalHeader()->setSectionResizeMode(4, QHeaderView::ResizeToContents);
    ui->tblSections->horizontalHeader()->setSectionResizeMode(5, QHeaderView::ResizeToContents);
    ui->tblSections->horizontalHeader()->setSectionResizeMode(6, QHeaderView::ResizeToContents);
    connect(ui->btnAddSection, &QPushButton::clicked, this, &RQrMenuEditor::addSection);
    connect(ui->btnRemoveSection, &QPushButton::clicked, this, &RQrMenuEditor::removeSection);
    if (ui->btnSaveSettings) {
        connect(ui->btnSaveSettings, &QPushButton::clicked, this, &RQrMenuEditor::saveSettings);
    }

    ui->tblBlocks->setHorizontalHeaderLabels({
        tr("Type"), tr("Name HY"), tr("Name RU"), tr("Name EN"),
        tr("Section"), tr("Order"), tr("Cols"), tr("Bullets"), tr("Price mode"), tr("Items")
    });
    ui->tblBlocks->verticalHeader()->setVisible(true);
    ui->tblBlocks->setEditTriggers(QAbstractItemView::NoEditTriggers);
    ui->tblBlocks->horizontalHeader()->setSectionResizeMode(0, QHeaderView::ResizeToContents);
    ui->tblBlocks->horizontalHeader()->setSectionResizeMode(1, QHeaderView::Stretch);
    ui->tblBlocks->horizontalHeader()->setSectionResizeMode(2, QHeaderView::Stretch);
    ui->tblBlocks->horizontalHeader()->setSectionResizeMode(3, QHeaderView::Stretch);
    ui->tblBlocks->horizontalHeader()->setSectionResizeMode(4, QHeaderView::Fixed);
    ui->tblBlocks->setColumnWidth(4, 180);
    ui->tblBlocks->horizontalHeader()->setSectionResizeMode(5, QHeaderView::ResizeToContents);
    ui->tblBlocks->horizontalHeader()->setSectionResizeMode(6, QHeaderView::ResizeToContents);
    ui->tblBlocks->horizontalHeader()->setSectionResizeMode(7, QHeaderView::ResizeToContents);
    ui->tblBlocks->horizontalHeader()->setSectionResizeMode(8, QHeaderView::ResizeToContents);
    ui->tblBlocks->horizontalHeader()->setSectionResizeMode(9, QHeaderView::ResizeToContents);
    connect(ui->btnAddBlock, &QPushButton::clicked, this, &RQrMenuEditor::addBlock);
    connect(ui->btnRemoveBlock, &QPushButton::clicked, this, &RQrMenuEditor::removeBlock);
    if (ui->btnMoveBlockSection) {
        connect(ui->btnMoveBlockSection, &QPushButton::clicked, this, &RQrMenuEditor::moveSelectedBlocksToSection);
    }
    connect(ui->cbBlockSectionFilter, QOverload<int>::of(&QComboBox::currentIndexChanged),
            this, &RQrMenuEditor::onBlockSectionFilterChanged);
    connect(ui->tblBlocks, &QTableWidget::itemSelectionChanged, this, &RQrMenuEditor::onBlocksSelectionChanged);
    connect(ui->btnAddBlockDish, &QPushButton::clicked, this, &RQrMenuEditor::addBlockDish);
    connect(ui->btnAddBlockHeader, &QPushButton::clicked, this, &RQrMenuEditor::addBlockHeader);
    connect(ui->btnAddBlockText, &QPushButton::clicked, this, &RQrMenuEditor::addBlockText);
    if (ui->btnAddBlockPrice) {
        connect(ui->btnAddBlockPrice, &QPushButton::clicked, this, &RQrMenuEditor::addBlockPrice);
    }
    connect(ui->btnRemoveBlockItem, &QPushButton::clicked, this, &RQrMenuEditor::removeBlockItem);
    connect(ui->btnBlockItemUp, &QPushButton::clicked, this, &RQrMenuEditor::moveBlockItemUp);
    connect(ui->btnBlockItemDown, &QPushButton::clicked, this, &RQrMenuEditor::moveBlockItemDown);
    connect(ui->tblBlockItems, &QTableWidget::cellDoubleClicked,
            this, &RQrMenuEditor::onBlockItemCellDoubleClicked);

    ui->tblBlockItems->setHorizontalHeaderLabels({
        tr("Kind"), tr("Name HY"), tr("Name RU"), tr("Name EN"),
        tr("Dish"), tr("Queue"), tr("Price mode"), tr("Price")
    });
    ui->tblBlockItems->verticalHeader()->setVisible(true);
    ui->tblBlockItems->setEditTriggers(QAbstractItemView::NoEditTriggers);
    ui->tblBlockItems->setSortingEnabled(false);
    ui->tblBlockItems->setSelectionBehavior(QAbstractItemView::SelectRows);
    ui->tblBlockItems->setSelectionMode(QAbstractItemView::SingleSelection);
    ui->tblBlockItems->horizontalHeader()->setSectionResizeMode(0, QHeaderView::ResizeToContents);
    ui->tblBlockItems->horizontalHeader()->setSectionResizeMode(1, QHeaderView::Stretch);
    ui->tblBlockItems->horizontalHeader()->setSectionResizeMode(2, QHeaderView::Stretch);
    ui->tblBlockItems->horizontalHeader()->setSectionResizeMode(3, QHeaderView::Stretch);
    ui->tblBlockItems->horizontalHeader()->setSectionResizeMode(4, QHeaderView::Stretch);
    ui->tblBlockItems->horizontalHeader()->setSectionResizeMode(5, QHeaderView::ResizeToContents);
    ui->tblBlockItems->horizontalHeader()->setSectionResizeMode(6, QHeaderView::ResizeToContents);
    ui->tblBlockItems->horizontalHeader()->setSectionResizeMode(7, QHeaderView::Fixed);
    ui->tblBlockItems->setColumnWidth(7, 180);

    ui->tblGroups->setHorizontalHeaderLabels({
        tr("Order"), tr("Section"), tr("Name"), tr("Pub"), tr("List")
    });
    ui->tblGroups->verticalHeader()->setVisible(true);
    ui->tblGroups->setEditTriggers(QAbstractItemView::NoEditTriggers);
    ui->tblGroups->horizontalHeader()->setSectionResizeMode(0, QHeaderView::ResizeToContents);
    ui->tblGroups->horizontalHeader()->setSectionResizeMode(1, QHeaderView::ResizeToContents);
    ui->tblGroups->horizontalHeader()->setSectionResizeMode(2, QHeaderView::Stretch);
    ui->tblGroups->horizontalHeader()->setSectionResizeMode(3, QHeaderView::ResizeToContents);
    ui->tblGroups->horizontalHeader()->setSectionResizeMode(4, QHeaderView::ResizeToContents);
}

int RQrMenuEditor::currentMenuId() const
{
    return ui->cbMenu ? ui->cbMenu->currentData().toInt() : 0;
}

int RQrMenuEditor::sourceGroupFilter() const
{
    return ui->cbSourceGroup->currentData().toInt();
}

int RQrMenuEditor::publishedGroupFilter() const
{
    return ui->cbPublishedGroup->currentData().toInt();
}

QString RQrMenuEditor::sourceSearchText() const
{
    return ui->leSourceSearch->text().trimmed();
}

QString RQrMenuEditor::publishedSearchText() const
{
    return ui->lePublishedSearch->text().trimmed();
}

bool RQrMenuEditor::textMatchesSearch(const QString &haystack, const QString &needle)
{
    if (needle.isEmpty()) {
        return true;
    }
    return haystack.contains(needle, Qt::CaseInsensitive);
}

QString RQrMenuEditor::groupLayout(int groupId) const
{
    for (const QJsonValue &v : mGroups) {
        const QJsonObject g = v.toObject();
        if (g.value(QStringLiteral("f_id")).toVariant().toInt() == groupId) {
            return g.value(QStringLiteral("f_layout")).toString(QStringLiteral("grid"));
        }
    }
    return QStringLiteral("grid");
}

void RQrMenuEditor::setStatus(const QString &text)
{
    ui->lbStatus->setText(text);
}

void RQrMenuEditor::onMenuChanged(int)
{
    reloadAll();
}

void RQrMenuEditor::reloadAll()
{
    reloadSections();
    reloadBlocks();
    reloadSource();
    reloadGroups();
    reloadPublished();
    reloadSettings();
}

int RQrMenuEditor::nextSectionNum() const
{
    int maxNum = 0;
    for (const QJsonValue &v : mSections) {
        maxNum = qMax(maxNum, v.toObject().value(QStringLiteral("f_num")).toVariant().toInt());
    }
    return maxNum + 1;
}

void RQrMenuEditor::onSourceGroupFilterChanged(int)
{
    fillSourceList();
}

void RQrMenuEditor::onPublishedGroupFilterChanged(int)
{
    fillPublishedList();
    clearPreview();
}

void RQrMenuEditor::onSourceSearchChanged(const QString &)
{
    fillSourceList();
}

void RQrMenuEditor::onPublishedSearchChanged(const QString &)
{
    fillPublishedList();
    clearPreview();
}

void RQrMenuEditor::fillGroupFilters()
{
    const int keepSource = sourceGroupFilter();
    const int keepPublished = publishedGroupFilter();

    auto refill = [this](QComboBox *cb, int keep) {
        QSignalBlocker blocker(cb);
        cb->clear();
        cb->addItem(tr("All groups"), 0);
        for (const QJsonValue &v : mGroups) {
            const QJsonObject g = v.toObject();
            cb->addItem(g.value(QStringLiteral("f_name")).toString(),
                        g.value(QStringLiteral("f_id")).toInt());
        }
        int idx = 0;
        for (int i = 0; i < cb->count(); ++i) {
            if (cb->itemData(i).toInt() == keep) {
                idx = i;
                break;
            }
        }
        cb->setCurrentIndex(idx);
    };
    refill(ui->cbSourceGroup, keepSource);
    refill(ui->cbPublishedGroup, keepPublished);
}

void RQrMenuEditor::reloadSettings()
{
    if (!mUser || !ui->chkLangHy) {
        return;
    }
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/settings"),
                       mUser->mSessionKey, this, QJsonObject{},
                       [this](const QJsonObject &jo) {
        const QJsonObject s = jo.value(QStringLiteral("settings")).toObject();
        const QSignalBlocker b1(ui->chkLangHy);
        const QSignalBlocker b2(ui->chkLangRu);
        const QSignalBlocker b3(ui->chkLangEn);
        ui->chkLangHy->setChecked(s.value(QStringLiteral("lang_hy")).toVariant().toInt() != 0);
        ui->chkLangRu->setChecked(s.value(QStringLiteral("lang_ru")).toVariant().toInt() != 0);
        ui->chkLangEn->setChecked(s.value(QStringLiteral("lang_en")).toVariant().toInt() != 0);
    });
}

void RQrMenuEditor::saveSettings()
{
    if (!mUser || !ui->chkLangHy) {
        return;
    }
    if (!ui->chkLangHy->isChecked() && !ui->chkLangRu->isChecked() && !ui->chkLangEn->isChecked()) {
        C5Message::error(tr("At least one language must be enabled"));
        return;
    }
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/save-settings"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("lang_hy"), ui->chkLangHy->isChecked() ? 1 : 0},
                        {QStringLiteral("lang_ru"), ui->chkLangRu->isChecked() ? 1 : 0},
                        {QStringLiteral("lang_en"), ui->chkLangEn->isChecked() ? 1 : 0}},
                       [this](const QJsonObject &) {
        setStatus(tr("Settings saved"));
    });
}

void RQrMenuEditor::reloadSections()
{
    if (!mUser) {
        return;
    }
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/sections"),
                       mUser->mSessionKey, this, QJsonObject{},
                       [this](const QJsonObject &jo) {
        mSections = jo.value(QStringLiteral("sections")).toArray();
        fillSectionsTable();
        fillBlockSectionFilter();
        if (!mGroups.isEmpty()) {
            fillGroupsTable();
        }
        if (!mBlocks.isEmpty()) {
            fillBlocksTable();
        }
    });
}

int RQrMenuEditor::blockSectionFilter() const
{
    return ui->cbBlockSectionFilter ? ui->cbBlockSectionFilter->currentData().toInt() : -1;
}

int RQrMenuEditor::selectedBlockId() const
{
    return mSelectedBlockId;
}

QList<int> RQrMenuEditor::selectedBlockIds() const
{
    QList<int> ids;
    QSet<int> seen;
    const auto ranges = ui->tblBlocks->selectedRanges();
    for (const QTableWidgetSelectionRange &range : ranges) {
        for (int r = range.topRow(); r <= range.bottomRow(); ++r) {
            QTableWidgetItem *it = ui->tblBlocks->item(r, 0);
            if (!it) {
                continue;
            }
            const int id = it->data(kRoleGroupId).toInt();
            if (id > 0 && !seen.contains(id)) {
                seen.insert(id);
                ids.append(id);
            }
        }
    }
    if (ids.isEmpty() && mSelectedBlockId > 0) {
        ids.append(mSelectedBlockId);
    }
    return ids;
}

void RQrMenuEditor::applyBlockSectionFilter(int sectionId)
{
    if (!ui->cbBlockSectionFilter) {
        return;
    }
    const QSignalBlocker blocker(ui->cbBlockSectionFilter);
    int idx = ui->cbBlockSectionFilter->findData(sectionId);
    if (idx < 0) {
        idx = ui->cbBlockSectionFilter->findData(-1);
    }
    if (idx >= 0) {
        ui->cbBlockSectionFilter->setCurrentIndex(idx);
    }
}

bool RQrMenuEditor::pickTargetSection(int *sectionIdOut, QString *sectionLabelOut)
{
    if (!sectionIdOut) {
        return false;
    }
    QStringList labels;
    QList<int> ids;
    labels << tr("(none / unassigned)");
    ids << 0;
    for (const QJsonValue &sv : mSections) {
        const QJsonObject s = sv.toObject();
        const int sid = s.value(QStringLiteral("f_id")).toVariant().toInt();
        if (sid <= 0) {
            continue;
        }
        const QString name = s.value(QStringLiteral("f_name_hy")).toString(
            s.value(QStringLiteral("f_name")).toString());
        labels << QStringLiteral("%1. %2")
                      .arg(s.value(QStringLiteral("f_num")).toVariant().toInt())
                      .arg(name);
        ids << sid;
    }
    bool ok = false;
    const QString chosen = QInputDialog::getItem(this, tr("Move to section"),
                                                 tr("Target section"), labels, 0, false, &ok);
    if (!ok) {
        return false;
    }
    const int idx = labels.indexOf(chosen);
    if (idx < 0 || idx >= ids.size()) {
        return false;
    }
    *sectionIdOut = ids.at(idx);
    if (sectionLabelOut) {
        *sectionLabelOut = chosen;
    }
    return true;
}

void RQrMenuEditor::moveBlocksToSection(const QList<int> &blockIds, int sectionId)
{
    if (!mUser || blockIds.isEmpty()) {
        return;
    }
    QJsonArray idsArr;
    for (int id : blockIds) {
        if (id > 0) {
            idsArr.append(id);
        }
    }
    if (idsArr.isEmpty()) {
        return;
    }
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/move-blocks"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("ids"), idsArr},
                        {QStringLiteral("section"), sectionId}},
                       [this, blockIds, sectionId](const QJsonObject &jo) {
        const QJsonArray moved = jo.value(QStringLiteral("moved")).toArray();
        QSet<int> movedSet;
        for (const QJsonValue &v : moved) {
            movedSet.insert(v.toVariant().toInt());
        }
        QJsonArray next;
        for (const QJsonValue &v : mBlocks) {
            QJsonObject b = v.toObject();
            const int id = b.value(QStringLiteral("f_id")).toVariant().toInt();
            if (movedSet.contains(id) || blockIds.contains(id)) {
                b.insert(QStringLiteral("f_section_id"), sectionId);
            }
            next.append(b);
        }
        mBlocks = next;
        applyBlockSectionFilter(sectionId);
        fillBlocksTable();
        setStatus(tr("Moved %1 block(s)").arg(movedSet.isEmpty() ? blockIds.size() : movedSet.size()));
    });
}

void RQrMenuEditor::moveSelectedBlocksToSection()
{
    const QList<int> ids = selectedBlockIds();
    if (ids.isEmpty()) {
        C5Message::error(tr("Select a block"));
        return;
    }
    int sectionId = 0;
    if (!pickTargetSection(&sectionId)) {
        return;
    }
    moveBlocksToSection(ids, sectionId);
}

QJsonObject RQrMenuEditor::blockById(int blockId) const
{
    for (const QJsonValue &v : mBlocks) {
        const QJsonObject b = v.toObject();
        if (b.value(QStringLiteral("f_id")).toVariant().toInt() == blockId) {
            return b;
        }
    }
    return {};
}

void RQrMenuEditor::fillBlockSectionFilter()
{
    if (!ui->cbBlockSectionFilter) {
        return;
    }
    const int keep = blockSectionFilter();
    const QSignalBlocker blocker(ui->cbBlockSectionFilter);
    ui->cbBlockSectionFilter->clear();
    ui->cbBlockSectionFilter->addItem(tr("All sections"), -1);
    ui->cbBlockSectionFilter->addItem(tr("(unassigned)"), 0);
    for (const QJsonValue &v : mSections) {
        const QJsonObject s = v.toObject();
        const int sid = s.value(QStringLiteral("f_id")).toVariant().toInt();
        const QString name = s.value(QStringLiteral("f_name_hy")).toString(
            s.value(QStringLiteral("f_name")).toString());
        ui->cbBlockSectionFilter->addItem(
            QStringLiteral("%1. %2").arg(s.value(QStringLiteral("f_num")).toVariant().toInt()).arg(name),
            sid);
    }
    int idx = 0;
    for (int i = 0; i < ui->cbBlockSectionFilter->count(); ++i) {
        if (ui->cbBlockSectionFilter->itemData(i).toInt() == keep) {
            idx = i;
            break;
        }
    }
    ui->cbBlockSectionFilter->setCurrentIndex(idx);
}

void RQrMenuEditor::reloadBlocks()
{
    if (!mUser) {
        return;
    }
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/blocks"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("with_items"), 1}},
                       [this](const QJsonObject &jo) {
        mBlocks = jo.value(QStringLiteral("blocks")).toArray();
        fillBlockSectionFilter();
        fillBlocksTable();
    });
}

void RQrMenuEditor::onBlockSectionFilterChanged(int)
{
    fillBlocksTable();
}

void RQrMenuEditor::fillBlocksTable()
{
    mBlocksBusy = true;
    const QSignalBlocker block(ui->tblBlocks);
    ui->tblBlocks->setSortingEnabled(false);
    ui->tblBlocks->setRowCount(0);
    const int filterSec = blockSectionFilter();
    const int keepSelected = mSelectedBlockId;

    for (const QJsonValue &v : mBlocks) {
        const QJsonObject b = v.toObject();
        const int bid = b.value(QStringLiteral("f_id")).toVariant().toInt();
        const int sid = b.value(QStringLiteral("f_section_id")).toVariant().toInt();
        if (filterSec >= 0) {
            if (filterSec == 0 && sid != 0) {
                continue;
            }
            if (filterSec > 0 && sid != filterSec) {
                continue;
            }
        }
        const QString type = b.value(QStringLiteral("f_type")).toString(QStringLiteral("grid"));
        const QString nameHy = b.value(QStringLiteral("f_name_hy")).toString(
            b.value(QStringLiteral("f_name")).toString());
        const QString nameRu = b.value(QStringLiteral("f_name_ru")).toString();
        const QString nameEn = b.value(QStringLiteral("f_name_en")).toString();
        const int order = b.value(QStringLiteral("f_order")).toVariant().toInt();
        int columns = b.value(QStringLiteral("f_columns")).toVariant().toInt();
        if (columns < 1) {
            columns = 1;
        }
        if (columns > 3) {
            columns = 3;
        }
        const QJsonValue bulletsVal = b.value(QStringLiteral("f_show_bullets"));
        const bool showBullets = bulletsVal.isUndefined() || bulletsVal.isNull()
            ? true
            : (bulletsVal.toVariant().toInt() != 0);
        const QString priceMode = b.value(QStringLiteral("f_price_mode")).toString(QStringLiteral("none"));
        int itemCount = b.value(QStringLiteral("f_item_count")).toVariant().toInt();
        if (itemCount <= 0) {
            itemCount = b.value(QStringLiteral("items")).toArray().size();
        }

        const int row = ui->tblBlocks->rowCount();
        ui->tblBlocks->insertRow(row);

        auto *typeItem = textItem(type);
        typeItem->setData(kRoleGroupId, bid);
        ui->tblBlocks->setItem(row, 0, typeItem);
        auto *cbType = new QComboBox(ui->tblBlocks);
        for (const char *t : {"grid", "list", "pricelist", "package"}) {
            cbType->addItem(QString::fromUtf8(t), QString::fromUtf8(t));
        }
        {
            const QSignalBlocker blocker(cbType);
            cbType->setCurrentIndex(qMax(0, cbType->findData(type)));
        }
        cbType->setProperty("blockId", bid);
        connect(cbType, QOverload<int>::of(&QComboBox::currentIndexChanged),
                this, &RQrMenuEditor::onBlockTypeChanged);
        ui->tblBlocks->setCellWidget(row, 0, cbType);

        ui->tblBlocks->setItem(row, 1, textItem(nameHy));
        auto *leHy = new QLineEdit(nameHy, ui->tblBlocks);
        leHy->setProperty("blockId", bid);
        connect(leHy, &QLineEdit::editingFinished, this, &RQrMenuEditor::onBlockNameHyEditingFinished);
        ui->tblBlocks->setCellWidget(row, 1, leHy);

        ui->tblBlocks->setItem(row, 2, textItem(nameRu));
        auto *leRu = new QLineEdit(nameRu, ui->tblBlocks);
        leRu->setProperty("blockId", bid);
        connect(leRu, &QLineEdit::editingFinished, this, &RQrMenuEditor::onBlockNameRuEditingFinished);
        ui->tblBlocks->setCellWidget(row, 2, leRu);

        ui->tblBlocks->setItem(row, 3, textItem(nameEn));
        auto *leEn = new QLineEdit(nameEn, ui->tblBlocks);
        leEn->setProperty("blockId", bid);
        connect(leEn, &QLineEdit::editingFinished, this, &RQrMenuEditor::onBlockNameEnEditingFinished);
        ui->tblBlocks->setCellWidget(row, 3, leEn);

        ui->tblBlocks->setItem(row, 4, textItem(QString::number(sid)));
        auto *cbSec = new QComboBox(ui->tblBlocks);
        cbSec->addItem(tr("(none)"), 0);
        for (const QJsonValue &sv : mSections) {
            const QJsonObject s = sv.toObject();
            const int ssid = s.value(QStringLiteral("f_id")).toVariant().toInt();
            const QString sname = s.value(QStringLiteral("f_name_hy")).toString(
                s.value(QStringLiteral("f_name")).toString());
            cbSec->addItem(QStringLiteral("%1. %2")
                               .arg(s.value(QStringLiteral("f_num")).toVariant().toInt())
                               .arg(sname),
                           ssid);
        }
        {
            const QSignalBlocker blocker(cbSec);
            const int secIdx = cbSec->findData(sid);
            cbSec->setCurrentIndex(secIdx >= 0 ? secIdx : 0);
        }
        cbSec->setProperty("blockId", bid);
        connect(cbSec, QOverload<int>::of(&QComboBox::currentIndexChanged),
                this, &RQrMenuEditor::onBlockSectionChanged);
        ui->tblBlocks->setCellWidget(row, 4, cbSec);

        ui->tblBlocks->setItem(row, 5, intItem(order));
        auto *spOrd = new QSpinBox(ui->tblBlocks);
        spOrd->setRange(0, 999999);
        spOrd->setValue(order);
        spOrd->setProperty("blockId", bid);
        connect(spOrd, &QSpinBox::editingFinished, this, &RQrMenuEditor::onBlockOrderEditingFinished);
        ui->tblBlocks->setCellWidget(row, 5, spOrd);

        ui->tblBlocks->setItem(row, 6, intItem(columns));
        auto *spCol = new QSpinBox(ui->tblBlocks);
        spCol->setRange(1, 3);
        spCol->setValue(qBound(1, columns, 3));
        spCol->setProperty("blockId", bid);
        connect(spCol, &QSpinBox::editingFinished, this, &RQrMenuEditor::onBlockColumnsEditingFinished);
        ui->tblBlocks->setCellWidget(row, 6, spCol);

        ui->tblBlocks->setItem(row, 7, textItem(showBullets ? QStringLiteral("1") : QStringLiteral("0")));
        auto *chkBullets = new QCheckBox(ui->tblBlocks);
        chkBullets->setChecked(showBullets);
        chkBullets->setProperty("blockId", bid);
        {
            const QSignalBlocker blocker(chkBullets);
            chkBullets->setChecked(showBullets);
        }
        connect(chkBullets, &QCheckBox::toggled, this, &RQrMenuEditor::onBlockShowBulletsToggled);
        ui->tblBlocks->setCellWidget(row, 7, chkBullets);

        ui->tblBlocks->setItem(row, 8, textItem(priceMode));
        auto *cbPm = new QComboBox(ui->tblBlocks);
        for (const char *pm : {"none", "fixed", "range"}) {
            cbPm->addItem(QString::fromUtf8(pm), QString::fromUtf8(pm));
        }
        {
            const QSignalBlocker blocker(cbPm);
            cbPm->setCurrentIndex(qMax(0, cbPm->findData(priceMode)));
        }
        cbPm->setProperty("blockId", bid);
        connect(cbPm, QOverload<int>::of(&QComboBox::currentIndexChanged),
                this, &RQrMenuEditor::onBlockPriceModeChanged);
        ui->tblBlocks->setCellWidget(row, 8, cbPm);

        ui->tblBlocks->setItem(row, 9, intItem(itemCount));
    }

    ui->tblBlocks->setSortingEnabled(true);
    mBlocksBusy = false;

    int restoredId = 0;
    if (keepSelected > 0) {
        for (int r = 0; r < ui->tblBlocks->rowCount(); ++r) {
            QTableWidgetItem *it = ui->tblBlocks->item(r, 0);
            if (it && it->data(kRoleGroupId).toInt() == keepSelected) {
                ui->tblBlocks->selectRow(r);
                restoredId = keepSelected;
                break;
            }
        }
    }
    // selectRow above is under QSignalBlocker — refresh items explicitly
    mSelectedBlockId = restoredId;
    fillBlockItemsTable(restoredId);
}

void RQrMenuEditor::onBlocksSelectionChanged()
{
    if (mBlocksBusy) {
        return;
    }
    const auto ranges = ui->tblBlocks->selectedRanges();
    if (ranges.isEmpty()) {
        mSelectedBlockId = 0;
        fillBlockItemsTable(0);
        return;
    }
    const int row = ranges.first().topRow();
    QTableWidgetItem *it = ui->tblBlocks->item(row, 0);
    mSelectedBlockId = it ? it->data(kRoleGroupId).toInt() : 0;
    fillBlockItemsTable(mSelectedBlockId);
}

void RQrMenuEditor::fillBlockItemsTable(int blockId)
{
    mBlockItemsBusy = true;
    const QSignalBlocker block(ui->tblBlockItems);
    ui->tblBlockItems->setSortingEnabled(false);
    ui->tblBlockItems->setRowCount(0);
    if (blockId <= 0) {
        mBlockItemsBusy = false;
        return;
    }
    const QJsonObject b = blockById(blockId);
    const QVector<QJsonObject> items = sortedBlockItems(b.value(QStringLiteral("items")).toArray());
    for (const QJsonObject &it : items) {
        const int iid = it.value(QStringLiteral("f_id")).toVariant().toInt();
        const QString kind = it.value(QStringLiteral("f_kind")).toString(QStringLiteral("dish"));
        const QString nameHy = it.value(QStringLiteral("f_name_hy")).toString(
            it.value(QStringLiteral("f_name")).toString());
        const QString nameRu = it.value(QStringLiteral("f_name_ru")).toString();
        const QString nameEn = it.value(QStringLiteral("f_name_en")).toString();
        const QString dishName = it.value(QStringLiteral("f_dish_name")).toString();
        const int queue = it.value(QStringLiteral("f_queue")).toVariant().toInt();
        const QString priceMode = it.value(QStringLiteral("f_price_mode")).toString(QStringLiteral("from_menu"));
        const double price = jsonPrice(it.value(QStringLiteral("f_price")));
        const double priceMin = jsonPrice(it.value(QStringLiteral("f_price_min")));
        const double priceMax = jsonPrice(it.value(QStringLiteral("f_price_max")));
        // dual: a/b → f_price / f_price_max; range: a–b → f_price_min / f_price_max
        double priceA = price;
        double priceB = priceMax > 0 ? priceMax : price;
        if (priceMode == QLatin1String("range")) {
            priceA = priceMin > 0 ? priceMin : price;
            priceB = priceMax > 0 ? priceMax : priceA;
        } else if (priceMode == QLatin1String("dual")) {
            priceA = price;
            priceB = priceMax > 0 ? priceMax : price;
        }

        const int row = ui->tblBlockItems->rowCount();
        ui->tblBlockItems->insertRow(row);

        auto *kindItem = textItem(kind);
        kindItem->setData(kRoleGroupId, iid);
        kindItem->setData(kRoleBlockItemQrId, it.value(QStringLiteral("f_qrmenu_id")).toVariant().toInt());
        kindItem->setData(kRoleBlockItemDishId, it.value(QStringLiteral("f_dish")).toVariant().toInt());
        ui->tblBlockItems->setItem(row, 0, kindItem);

        ui->tblBlockItems->setItem(row, 1, textItem(nameHy));
        auto *leHy = new QLineEdit(nameHy, ui->tblBlockItems);
        leHy->setProperty("itemId", iid);
        connect(leHy, &QLineEdit::editingFinished, this, &RQrMenuEditor::onBlockItemNameHyEditingFinished);
        ui->tblBlockItems->setCellWidget(row, 1, leHy);

        ui->tblBlockItems->setItem(row, 2, textItem(nameRu));
        ui->tblBlockItems->setItem(row, 3, textItem(nameEn));
        auto *dishNameItem = textItem(dishName);
        dishNameItem->setData(kRoleBlockItemDishId, it.value(QStringLiteral("f_dish")).toVariant().toInt());
        ui->tblBlockItems->setItem(row, 4, dishNameItem);

        ui->tblBlockItems->setItem(row, 5, intItem(queue));
        auto *spQ = new QSpinBox(ui->tblBlockItems);
        spQ->setRange(0, 999999);
        spQ->setValue(queue);
        spQ->setProperty("itemId", iid);
        connect(spQ, &QSpinBox::editingFinished, this, &RQrMenuEditor::onBlockItemQueueEditingFinished);
        ui->tblBlockItems->setCellWidget(row, 5, spQ);

        ui->tblBlockItems->setItem(row, 6, textItem(priceMode));
        auto *cbPm = new QComboBox(ui->tblBlockItems);
        for (const char *pm : {"from_menu", "fixed", "dual", "range", "none"}) {
            cbPm->addItem(QString::fromUtf8(pm), QString::fromUtf8(pm));
        }
        cbPm->setCurrentIndex(qMax(0, cbPm->findData(priceMode)));
        cbPm->setProperty("itemId", iid);
        connect(cbPm, QOverload<int>::of(&QComboBox::currentIndexChanged),
                this, &RQrMenuEditor::onBlockItemPriceModeChanged);
        ui->tblBlockItems->setCellWidget(row, 6, cbPm);

        ui->tblBlockItems->setItem(row, 7, numberItem(priceA, 0));
        QWidget *priceEdit = makeBlockItemPriceEditor(
            ui->tblBlockItems, iid, priceMode, kind, priceA, priceB,
            [this, iid]() { onBlockItemPriceEditingFinishedFor(iid); });
        ui->tblBlockItems->setCellWidget(row, 7, priceEdit);
    }
    mBlockItemsBusy = false;
}

void RQrMenuEditor::saveBlockRow(int blockId)
{
    if (!mUser || blockId <= 0 || mBlocksBusy) {
        return;
    }
    int row = -1;
    for (int r = 0; r < ui->tblBlocks->rowCount(); ++r) {
        QTableWidgetItem *it = ui->tblBlocks->item(r, 0);
        if (it && it->data(kRoleGroupId).toInt() == blockId) {
            row = r;
            break;
        }
    }
    if (row < 0) {
        return;
    }
    auto *cbType = qobject_cast<QComboBox *>(ui->tblBlocks->cellWidget(row, 0));
    auto *leHy = qobject_cast<QLineEdit *>(ui->tblBlocks->cellWidget(row, 1));
    auto *leRu = qobject_cast<QLineEdit *>(ui->tblBlocks->cellWidget(row, 2));
    auto *leEn = qobject_cast<QLineEdit *>(ui->tblBlocks->cellWidget(row, 3));
    auto *cbSec = qobject_cast<QComboBox *>(ui->tblBlocks->cellWidget(row, 4));
    auto *spOrd = qobject_cast<QSpinBox *>(ui->tblBlocks->cellWidget(row, 5));
    auto *spCol = qobject_cast<QSpinBox *>(ui->tblBlocks->cellWidget(row, 6));
    auto *chkBullets = qobject_cast<QCheckBox *>(ui->tblBlocks->cellWidget(row, 7));
    auto *cbPm = qobject_cast<QComboBox *>(ui->tblBlocks->cellWidget(row, 8));
    if (!cbType || !leHy || !spOrd) {
        return;
    }
    const QJsonObject prev = blockById(blockId);
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/save-block"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("id"), blockId},
                        {QStringLiteral("type"), cbType->currentData().toString()},
                        {QStringLiteral("name_hy"), leHy->text().trimmed()},
                        {QStringLiteral("name_ru"), leRu ? leRu->text().trimmed() : QString()},
                        {QStringLiteral("name_en"), leEn ? leEn->text().trimmed() : QString()},
                        {QStringLiteral("section"), cbSec ? cbSec->currentData().toInt() : 0},
                        {QStringLiteral("order"), spOrd->value()},
                        {QStringLiteral("columns"), spCol ? spCol->value() : 1},
                        {QStringLiteral("show_bullets"), chkBullets && chkBullets->isChecked() ? 1 : 0},
                        {QStringLiteral("price_mode"), cbPm ? cbPm->currentData().toString() : QStringLiteral("none")},
                        {QStringLiteral("price"), jsonPrice(prev.value(QStringLiteral("f_price")))},
                        {QStringLiteral("price_min"), jsonPrice(prev.value(QStringLiteral("f_price_min")))},
                        {QStringLiteral("price_max"), jsonPrice(prev.value(QStringLiteral("f_price_max")))}},
                       [this](const QJsonObject &jo) {
        const QJsonObject block = jo.value(QStringLiteral("block")).toObject();
        const int id = block.value(QStringLiteral("f_id")).toVariant().toInt();
        QJsonArray next;
        bool replaced = false;
        for (const QJsonValue &v : mBlocks) {
            QJsonObject b = v.toObject();
            if (b.value(QStringLiteral("f_id")).toVariant().toInt() == id) {
                next.append(block);
                replaced = true;
            } else {
                next.append(b);
            }
        }
        if (!replaced && id > 0) {
            next.append(block);
        }
        mBlocks = next;
        // Follow the block into its section after a section change.
        const int sid = block.value(QStringLiteral("f_section_id")).toVariant().toInt();
        const int filterSec = blockSectionFilter();
        if (filterSec >= 0 && sid != filterSec) {
            applyBlockSectionFilter(sid);
        }
        mSelectedBlockId = id;
        fillBlocksTable();
        setStatus(tr("Block saved"));
    });
}

void RQrMenuEditor::onBlockTypeChanged(int)
{
    auto *cb = qobject_cast<QComboBox *>(sender());
    if (!cb || mBlocksBusy) {
        return;
    }
    saveBlockRow(cb->property("blockId").toInt());
}

void RQrMenuEditor::onBlockNameHyEditingFinished()
{
    auto *le = qobject_cast<QLineEdit *>(sender());
    if (!le || mBlocksBusy) {
        return;
    }
    saveBlockRow(le->property("blockId").toInt());
}

void RQrMenuEditor::onBlockNameRuEditingFinished()
{
    onBlockNameHyEditingFinished();
}

void RQrMenuEditor::onBlockNameEnEditingFinished()
{
    onBlockNameHyEditingFinished();
}

void RQrMenuEditor::onBlockSectionChanged(int)
{
    auto *cb = qobject_cast<QComboBox *>(sender());
    if (!cb || mBlocksBusy) {
        return;
    }
    saveBlockRow(cb->property("blockId").toInt());
}

void RQrMenuEditor::onBlockOrderEditingFinished()
{
    auto *sp = qobject_cast<QSpinBox *>(sender());
    if (!sp || mBlocksBusy) {
        return;
    }
    saveBlockRow(sp->property("blockId").toInt());
}

void RQrMenuEditor::onBlockColumnsEditingFinished()
{
    auto *sp = qobject_cast<QSpinBox *>(sender());
    if (!sp || mBlocksBusy) {
        return;
    }
    saveBlockRow(sp->property("blockId").toInt());
}

void RQrMenuEditor::onBlockShowBulletsToggled(bool)
{
    auto *chk = qobject_cast<QCheckBox *>(sender());
    if (!chk || mBlocksBusy) {
        return;
    }
    saveBlockRow(chk->property("blockId").toInt());
}

void RQrMenuEditor::onBlockPriceModeChanged(int)
{
    auto *cb = qobject_cast<QComboBox *>(sender());
    if (!cb || mBlocksBusy) {
        return;
    }
    saveBlockRow(cb->property("blockId").toInt());
}

void RQrMenuEditor::addBlock()
{
    if (!mUser) {
        return;
    }
    const QString type = ui->cbNewBlockType
        ? ui->cbNewBlockType->currentText().trimmed().toLower()
        : QStringLiteral("grid");
    int sectionId = blockSectionFilter();
    if (sectionId < 0) {
        sectionId = 0;
    }
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/save-block"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("type"), type},
                        {QStringLiteral("name_hy"), tr("New block")},
                        {QStringLiteral("section"), sectionId},
                        {QStringLiteral("order"), 0},
                        {QStringLiteral("columns"), 1},
                        {QStringLiteral("price_mode"), QStringLiteral("none")}},
                       [this](const QJsonObject &) {
        reloadBlocks();
        setStatus(tr("Block added"));
    });
}

void RQrMenuEditor::removeBlock()
{
    if (!mUser) {
        return;
    }
    const int blockId = selectedBlockId();
    if (blockId <= 0) {
        C5Message::error(tr("Select a block"));
        return;
    }
    if (C5Message::question(tr("Remove selected block?")) != QDialog::Accepted) {
        return;
    }
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/remove-block"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("id"), blockId}},
                       [this](const QJsonObject &) {
        mSelectedBlockId = 0;
        reloadBlocks();
        setStatus(tr("Block removed"));
    });
}

void RQrMenuEditor::saveBlockItemRow(int itemId)
{
    if (!mUser || itemId <= 0 || mBlockItemsBusy) {
        return;
    }
    int row = -1;
    for (int r = 0; r < ui->tblBlockItems->rowCount(); ++r) {
        QTableWidgetItem *it = ui->tblBlockItems->item(r, 0);
        if (it && it->data(kRoleGroupId).toInt() == itemId) {
            row = r;
            break;
        }
    }
    if (row < 0) {
        return;
    }
    auto *leHy = qobject_cast<QLineEdit *>(ui->tblBlockItems->cellWidget(row, 1));
    auto *spQ = qobject_cast<QSpinBox *>(ui->tblBlockItems->cellWidget(row, 5));
    auto *cbPm = qobject_cast<QComboBox *>(ui->tblBlockItems->cellWidget(row, 6));
    QWidget *priceWrap = ui->tblBlockItems->cellWidget(row, 7);
    QTableWidgetItem *kindItem = ui->tblBlockItems->item(row, 0);
    const QString kind = kindItem ? kindItem->text() : QStringLiteral("dish");
    const int qrmenuId = kindItem ? kindItem->data(kRoleBlockItemQrId).toInt() : 0;
    const int dishId = kindItem ? kindItem->data(kRoleBlockItemDishId).toInt() : 0;
    const QString priceMode = cbPm ? cbPm->currentData().toString() : QStringLiteral("from_menu");
    QJsonObject payload{
        {QStringLiteral("id"), itemId},
        {QStringLiteral("block"), selectedBlockId()},
        {QStringLiteral("kind"), kind},
        {QStringLiteral("qrmenu"), qrmenuId},
        {QStringLiteral("dish"), dishId},
        {QStringLiteral("name_hy"), leHy ? leHy->text().trimmed() : QString()},
        {QStringLiteral("queue"), spQ ? spQ->value() : 0},
        {QStringLiteral("price_mode"), priceMode},
    };
    // fixed: price; dual: price / price_max; range: price_min – price_max
    if (priceMode == QLatin1String("fixed")
        || priceMode == QLatin1String("dual")
        || priceMode == QLatin1String("range")
        || kind == QLatin1String("price")) {
        double priceA = 0;
        double priceB = 0;
        readBlockItemPriceEditor(priceWrap, &priceA, &priceB);
        if (priceMode == QLatin1String("dual")) {
            payload.insert(QStringLiteral("price"), priceA);
            payload.insert(QStringLiteral("price_max"), priceB);
        } else if (priceMode == QLatin1String("range")) {
            payload.insert(QStringLiteral("price"), priceA);
            payload.insert(QStringLiteral("price_min"), priceA);
            payload.insert(QStringLiteral("price_max"), priceB);
        } else {
            payload.insert(QStringLiteral("price"), priceA);
        }
    }
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/save-block-item"),
                       mUser->mSessionKey, this,
                       payload,
                       [this](const QJsonObject &jo) {
        const int blockId = selectedBlockId();
        QJsonArray items = jo.value(QStringLiteral("items")).toArray();
        QJsonArray next;
        for (const QJsonValue &v : mBlocks) {
            QJsonObject b = v.toObject();
            if (b.value(QStringLiteral("f_id")).toVariant().toInt() == blockId) {
                b.insert(QStringLiteral("items"), items);
                b.insert(QStringLiteral("f_item_count"), items.size());
            }
            next.append(b);
        }
        mBlocks = next;
        fillBlockItemsTable(blockId);
        setStatus(tr("Item saved"));
    });
}

void RQrMenuEditor::onBlockItemNameHyEditingFinished()
{
    auto *le = qobject_cast<QLineEdit *>(sender());
    if (!le || mBlockItemsBusy) {
        return;
    }
    saveBlockItemRow(le->property("itemId").toInt());
}

void RQrMenuEditor::onBlockItemQueueEditingFinished()
{
    auto *sp = qobject_cast<QSpinBox *>(sender());
    if (!sp || mBlockItemsBusy) {
        return;
    }
    saveBlockItemRow(sp->property("itemId").toInt());
}

void RQrMenuEditor::onBlockItemPriceModeChanged(int)
{
    auto *cb = qobject_cast<QComboBox *>(sender());
    if (!cb || mBlockItemsBusy) {
        return;
    }
    const int itemId = cb->property("itemId").toInt();
    for (int r = 0; r < ui->tblBlockItems->rowCount(); ++r) {
        QTableWidgetItem *it = ui->tblBlockItems->item(r, 0);
        if (!it || it->data(kRoleGroupId).toInt() != itemId) {
            continue;
        }
        configureBlockItemPriceEditor(ui->tblBlockItems->cellWidget(r, 7),
                                      cb->currentData().toString(), it->text());
        break;
    }
    saveBlockItemRow(itemId);
}

void RQrMenuEditor::onBlockItemPriceEditingFinished()
{
    auto *le = qobject_cast<C5LineEdit *>(sender());
    if (!le || mBlockItemsBusy) {
        return;
    }
    onBlockItemPriceEditingFinishedFor(le->property("itemId").toInt());
}

void RQrMenuEditor::onBlockItemPriceEditingFinishedFor(int itemId)
{
    if (mBlockItemsBusy || itemId <= 0) {
        return;
    }
    saveBlockItemRow(itemId);
}

void RQrMenuEditor::addBlockDish()
{
    if (!mUser) {
        return;
    }
    const int blockId = selectedBlockId();
    if (blockId <= 0) {
        C5Message::error(tr("Select a block"));
        return;
    }

    // C5Selector: dishes from source menu (publish-on-add if not yet in c_qrmenu).
    const int menuId = currentMenuId();
    QString query = QStringLiteral(
        "SELECT g.f_id, gr.f_name AS f_groupname, g.f_name AS f_goodsname, "
        "COALESCE(mm.f_price, 0) AS f_price, mm.f_menu "
        "FROM c_menu mm "
        "INNER JOIN c_goods g ON g.f_id = mm.f_dish "
        "LEFT JOIN c_groups gr ON gr.f_id = g.f_group "
        "INNER JOIN c_menu_names mn ON mn.f_id = mm.f_menu AND mn.f_enabled = 1 "
        "WHERE mm.f_state = 1 ");
    if (menuId > 0) {
        query += QStringLiteral("AND mm.f_menu = %1 ").arg(menuId);
    }
    query += QStringLiteral("ORDER BY gr.f_name, g.f_name");

    QHash<QString, QString> trans;
    trans[QStringLiteral("f_id")] = tr("Code");
    trans[QStringLiteral("f_groupname")] = tr("Group");
    trans[QStringLiteral("f_goodsname")] = tr("Name");
    trans[QStringLiteral("f_price")] = tr("Price");
    trans[QStringLiteral("f_menu")] = tr("Menu");

    QJsonArray vals;
    if (!C5Selector::getValues(mUser, query, vals, trans)) {
        return;
    }
    const int dishId = vals.at(1).toInt();
    if (dishId <= 0) {
        C5Message::error(tr("Could not add goods without code"));
        return;
    }
    const int dishMenuId = vals.size() > 5 ? vals.at(5).toInt() : menuId;

    const int queue = blockById(blockId).value(QStringLiteral("items")).toArray().size();
    QJsonObject body{
        {QStringLiteral("block"), blockId},
        {QStringLiteral("kind"), QStringLiteral("dish")},
        {QStringLiteral("dish"), dishId},
        {QStringLiteral("queue"), queue},
        {QStringLiteral("price_mode"), QStringLiteral("from_menu")},
    };
    if (dishMenuId > 0) {
        body.insert(QStringLiteral("menu"), dishMenuId);
    }
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/save-block-item"),
                       mUser->mSessionKey, this, body,
                       [this](const QJsonObject &) {
        reloadBlocks();
        reloadPublished();
        setStatus(tr("Dish added to block"));
    });
}

void RQrMenuEditor::addBlockHeader()
{
    if (!mUser) {
        return;
    }
    const int blockId = selectedBlockId();
    if (blockId <= 0) {
        C5Message::error(tr("Select a block"));
        return;
    }
    bool ok = false;
    const QString name = QInputDialog::getText(this, tr("Header"), tr("Header text (HY)"),
                                               QLineEdit::Normal, QString(), &ok);
    if (!ok || name.trimmed().isEmpty()) {
        return;
    }
    const int queue = blockById(blockId).value(QStringLiteral("items")).toArray().size();
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/save-block-item"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("block"), blockId},
                        {QStringLiteral("kind"), QStringLiteral("header")},
                        {QStringLiteral("name_hy"), name.trimmed()},
                        {QStringLiteral("queue"), queue},
                        {QStringLiteral("price_mode"), QStringLiteral("none")}},
                       [this](const QJsonObject &) {
        reloadBlocks();
        setStatus(tr("Header added"));
    });
}

void RQrMenuEditor::addBlockText()
{
    if (!mUser) {
        return;
    }
    const int blockId = selectedBlockId();
    if (blockId <= 0) {
        C5Message::error(tr("Select a block"));
        return;
    }
    bool ok = false;
    const QString name = QInputDialog::getText(this, tr("Text"), tr("Text line (HY)"),
                                               QLineEdit::Normal, QString(), &ok);
    if (!ok || name.trimmed().isEmpty()) {
        return;
    }
    const int queue = blockById(blockId).value(QStringLiteral("items")).toArray().size();
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/save-block-item"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("block"), blockId},
                        {QStringLiteral("kind"), QStringLiteral("text")},
                        {QStringLiteral("name_hy"), name.trimmed()},
                        {QStringLiteral("queue"), queue},
                        {QStringLiteral("price_mode"), QStringLiteral("none")}},
                       [this](const QJsonObject &) {
        reloadBlocks();
        setStatus(tr("Text added"));
    });
}

void RQrMenuEditor::addBlockPrice()
{
    if (!mUser) {
        return;
    }
    const int blockId = selectedBlockId();
    if (blockId <= 0) {
        C5Message::error(tr("Select a block"));
        return;
    }
    bool ok = false;
    const double price = QInputDialog::getDouble(this, tr("Price"), tr("Cluster price"),
                                                 0, 0, 99999999, 0, &ok);
    if (!ok || price <= 0) {
        return;
    }
    const int queue = blockById(blockId).value(QStringLiteral("items")).toArray().size();
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/save-block-item"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("block"), blockId},
                        {QStringLiteral("kind"), QStringLiteral("price")},
                        {QStringLiteral("queue"), queue},
                        {QStringLiteral("price_mode"), QStringLiteral("fixed")},
                        {QStringLiteral("price"), price}},
                       [this](const QJsonObject &) {
        reloadBlocks();
        setStatus(tr("Price added"));
    });
}

void RQrMenuEditor::removeBlockItem()
{
    if (!mUser) {
        return;
    }
    const int itemId = selectedBlockItemId();
    if (itemId <= 0) {
        C5Message::error(tr("Select an item"));
        return;
    }
    if (C5Message::question(tr("Remove selected item?")) != QDialog::Accepted) {
        return;
    }
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/remove-block-item"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("id"), itemId}},
                       [this](const QJsonObject &) {
        reloadBlocks();
        setStatus(tr("Item removed"));
    });
}

int RQrMenuEditor::selectedBlockItemId() const
{
    const auto ranges = ui->tblBlockItems->selectedRanges();
    if (ranges.isEmpty()) {
        return 0;
    }
    QTableWidgetItem *it = ui->tblBlockItems->item(ranges.first().topRow(), 0);
    return it ? it->data(kRoleGroupId).toInt() : 0;
}

void RQrMenuEditor::selectBlockItemId(int itemId)
{
    if (itemId <= 0) {
        return;
    }
    for (int r = 0; r < ui->tblBlockItems->rowCount(); ++r) {
        QTableWidgetItem *it = ui->tblBlockItems->item(r, 0);
        if (it && it->data(kRoleGroupId).toInt() == itemId) {
            ui->tblBlockItems->selectRow(r);
            return;
        }
    }
}

void RQrMenuEditor::moveBlockItemUp()
{
    moveBlockItem(-1);
}

void RQrMenuEditor::moveBlockItemDown()
{
    moveBlockItem(1);
}

void RQrMenuEditor::moveBlockItem(int delta)
{
    if (!mUser || delta == 0 || mBlockItemsBusy) {
        return;
    }
    const int blockId = selectedBlockId();
    if (blockId <= 0) {
        C5Message::error(tr("Select a block"));
        return;
    }
    const int itemId = selectedBlockItemId();
    if (itemId <= 0) {
        C5Message::error(tr("Select an item"));
        return;
    }

    QVector<QJsonObject> items = sortedBlockItems(
        blockById(blockId).value(QStringLiteral("items")).toArray());

    int idx = -1;
    for (int i = 0; i < items.size(); ++i) {
        if (items.at(i).value(QStringLiteral("f_id")).toVariant().toInt() == itemId) {
            idx = i;
            break;
        }
    }
    const int swapIdx = idx + delta;
    if (idx < 0 || swapIdx < 0 || swapIdx >= items.size()) {
        return;
    }

    const QJsonObject a = items.at(idx);
    const QJsonObject b = items.at(swapIdx);
    const int idA = a.value(QStringLiteral("f_id")).toVariant().toInt();
    const int idB = b.value(QStringLiteral("f_id")).toVariant().toInt();
    items[idx] = b;
    items[swapIdx] = a;

    QVector<QPair<int, int>> updates;
    for (int i = 0; i < items.size(); ++i) {
        const QJsonObject &it = items.at(i);
        const int iid = it.value(QStringLiteral("f_id")).toVariant().toInt();
        const int oldQ = it.value(QStringLiteral("f_queue")).toVariant().toInt();
        if (oldQ != i) {
            updates.append(qMakePair(iid, i));
        }
    }
    if (updates.isEmpty()) {
        updates.append(qMakePair(idB, idx));
        updates.append(qMakePair(idA, swapIdx));
    }

    mBlockItemsBusy = true;
    auto saveNext = std::make_shared<std::function<void(int)>>();
    *saveNext = [this, updates, idA, saveNext](int i) {
        if (i >= updates.size()) {
            mBlockItemsBusy = false;
            NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/blocks"),
                               mUser->mSessionKey, this,
                               {{QStringLiteral("with_items"), 1}},
                               [this, idA](const QJsonObject &jo) {
                mBlocks = jo.value(QStringLiteral("blocks")).toArray();
                fillBlockSectionFilter();
                fillBlocksTable();
                selectBlockItemId(idA);
                setStatus(tr("Item order updated"));
            });
            return;
        }
        NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/save-block-item"),
                           mUser->mSessionKey, this,
                           {{QStringLiteral("id"), updates.at(i).first},
                            {QStringLiteral("queue"), updates.at(i).second}},
                           [saveNext, i](const QJsonObject &) {
            (*saveNext)(i + 1);
        });
    };
    (*saveNext)(0);
}

void RQrMenuEditor::fillSectionsTable()
{
    mSectionsBusy = true;
    const QSignalBlocker block(ui->tblSections);
    ui->tblSections->setSortingEnabled(false);
    ui->tblSections->setRowCount(0);
    for (const QJsonValue &v : mSections) {
        const QJsonObject s = v.toObject();
        const int sid = s.value(QStringLiteral("f_id")).toVariant().toInt();
        const int num = s.value(QStringLiteral("f_num")).toVariant().toInt();
        const int order = s.value(QStringLiteral("f_order")).toVariant().toInt();
        const QString nameHy = s.value(QStringLiteral("f_name_hy")).toString(
            s.value(QStringLiteral("f_name")).toString());
        const QString nameRu = s.value(QStringLiteral("f_name_ru")).toString();
        const QString nameEn = s.value(QStringLiteral("f_name_en")).toString();
        const QJsonValue enVal = s.value(QStringLiteral("f_enabled"));
        const bool enabled = enVal.isUndefined() || enVal.isNull()
            ? true
            : (enVal.toVariant().toInt() != 0);
        const QJsonValue navVal = s.value(QStringLiteral("f_show_in_menu"));
        const bool showInMenu = navVal.isUndefined() || navVal.isNull()
            ? true
            : (navVal.toVariant().toInt() != 0);
        const int row = ui->tblSections->rowCount();
        ui->tblSections->insertRow(row);

        auto *numItem = intItem(num);
        numItem->setData(kRoleGroupId, sid);
        ui->tblSections->setItem(row, 0, numItem);
        auto *spNum = new QSpinBox(ui->tblSections);
        spNum->setRange(1, 999999);
        spNum->setValue(num);
        spNum->setProperty("sectionId", sid);
        spNum->setProperty("savedNum", num);
        connect(spNum, &QSpinBox::editingFinished, this, &RQrMenuEditor::onSectionNumEditingFinished);
        ui->tblSections->setCellWidget(row, 0, spNum);

        ui->tblSections->setItem(row, 1, textItem(nameHy));
        auto *leHy = new QLineEdit(nameHy, ui->tblSections);
        leHy->setProperty("sectionId", sid);
        leHy->setProperty("savedName", nameHy);
        connect(leHy, &QLineEdit::editingFinished, this, &RQrMenuEditor::onSectionNameHyEditingFinished);
        ui->tblSections->setCellWidget(row, 1, leHy);

        ui->tblSections->setItem(row, 2, textItem(nameRu));
        auto *leRu = new QLineEdit(nameRu, ui->tblSections);
        leRu->setProperty("sectionId", sid);
        leRu->setProperty("savedName", nameRu);
        connect(leRu, &QLineEdit::editingFinished, this, &RQrMenuEditor::onSectionNameRuEditingFinished);
        ui->tblSections->setCellWidget(row, 2, leRu);

        ui->tblSections->setItem(row, 3, textItem(nameEn));
        auto *leEn = new QLineEdit(nameEn, ui->tblSections);
        leEn->setProperty("sectionId", sid);
        leEn->setProperty("savedName", nameEn);
        connect(leEn, &QLineEdit::editingFinished, this, &RQrMenuEditor::onSectionNameEnEditingFinished);
        ui->tblSections->setCellWidget(row, 3, leEn);

        ui->tblSections->setItem(row, 4, intItem(order));
        auto *spOrd = new QSpinBox(ui->tblSections);
        spOrd->setRange(0, 999999);
        spOrd->setValue(order < 0 ? 0 : order);
        spOrd->setProperty("sectionId", sid);
        spOrd->setProperty("savedOrder", spOrd->value());
        connect(spOrd, &QSpinBox::editingFinished, this, &RQrMenuEditor::onSectionOrderEditingFinished);
        ui->tblSections->setCellWidget(row, 4, spOrd);

        auto *chkShow = new QCheckBox(ui->tblSections);
        chkShow->setProperty("sectionId", sid);
        {
            const QSignalBlocker blocker(chkShow);
            chkShow->setChecked(enabled);
        }
        connect(chkShow, &QCheckBox::toggled, this, &RQrMenuEditor::onSectionEnabledToggled);
        ui->tblSections->setCellWidget(row, 5, chkShow);

        auto *chkNav = new QCheckBox(ui->tblSections);
        chkNav->setProperty("sectionId", sid);
        {
            const QSignalBlocker blocker(chkNav);
            chkNav->setChecked(showInMenu);
        }
        connect(chkNav, &QCheckBox::toggled, this, &RQrMenuEditor::onSectionShowInMenuToggled);
        ui->tblSections->setCellWidget(row, 6, chkNav);
    }
    ui->tblSections->setSortingEnabled(true);
    mSectionsBusy = false;
}

void RQrMenuEditor::saveSectionRow(int sectionId)
{
    if (!mUser || sectionId <= 0) {
        return;
    }
    int row = -1;
    for (int r = 0; r < ui->tblSections->rowCount(); ++r) {
        QTableWidgetItem *it = ui->tblSections->item(r, 0);
        if (it && it->data(kRoleGroupId).toInt() == sectionId) {
            row = r;
            break;
        }
    }
    if (row < 0) {
        return;
    }
    auto *spNum = qobject_cast<QSpinBox *>(ui->tblSections->cellWidget(row, 0));
    auto *leHy = qobject_cast<QLineEdit *>(ui->tblSections->cellWidget(row, 1));
    auto *leRu = qobject_cast<QLineEdit *>(ui->tblSections->cellWidget(row, 2));
    auto *leEn = qobject_cast<QLineEdit *>(ui->tblSections->cellWidget(row, 3));
    auto *spOrd = qobject_cast<QSpinBox *>(ui->tblSections->cellWidget(row, 4));
    auto *chkShow = qobject_cast<QCheckBox *>(ui->tblSections->cellWidget(row, 5));
    auto *chkNav = qobject_cast<QCheckBox *>(ui->tblSections->cellWidget(row, 6));
    if (!spNum || !leHy || !leRu || !leEn || !spOrd) {
        return;
    }
    const QString nameHy = leHy->text().trimmed();
    if (nameHy.isEmpty()) {
        C5Message::error(tr("HY name required"));
        return;
    }
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/save-section"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("id"), sectionId},
                        {QStringLiteral("num"), spNum->value()},
                        {QStringLiteral("name_hy"), nameHy},
                        {QStringLiteral("name_ru"), leRu->text().trimmed()},
                        {QStringLiteral("name_en"), leEn->text().trimmed()},
                        {QStringLiteral("order"), spOrd->value()},
                        {QStringLiteral("enabled"), chkShow && chkShow->isChecked() ? 1 : 0},
                        {QStringLiteral("show_in_menu"), chkNav && chkNav->isChecked() ? 1 : 0}},
                       [this, spNum, leHy, leRu, leEn, spOrd](const QJsonObject &) {
        spNum->setProperty("savedNum", spNum->value());
        leHy->setProperty("savedName", leHy->text().trimmed());
        leRu->setProperty("savedName", leRu->text().trimmed());
        leEn->setProperty("savedName", leEn->text().trimmed());
        spOrd->setProperty("savedOrder", spOrd->value());
        setStatus(tr("Section saved"));
        reloadSections();
        reloadGroups();
    });
}

void RQrMenuEditor::addSection()
{
    if (!mUser) {
        return;
    }
    const int num = nextSectionNum();
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/save-section"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("num"), num},
                        {QStringLiteral("name_hy"), tr("Section %1").arg(num)},
                        {QStringLiteral("name_ru"), QString()},
                        {QStringLiteral("name_en"), QString()},
                        {QStringLiteral("order"), num}},
                       [this](const QJsonObject &) {
        setStatus(tr("Section added"));
        reloadSections();
        reloadGroups();
    });
}

void RQrMenuEditor::removeSection()
{
    if (!mUser) {
        return;
    }
    const auto rows = ui->tblSections->selectionModel()->selectedRows();
    if (rows.isEmpty()) {
        C5Message::error(tr("Select a section"));
        return;
    }
    const int row = rows.first().row();
    QTableWidgetItem *it = ui->tblSections->item(row, 0);
    const int sid = it ? it->data(kRoleGroupId).toInt() : 0;
    if (sid <= 0) {
        return;
    }
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/remove-section"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("id"), sid}},
                       [this](const QJsonObject &) {
        setStatus(tr("Section removed"));
        reloadSections();
        reloadGroups();
    });
}

void RQrMenuEditor::onSectionNumEditingFinished()
{
    if (mSectionsBusy || !mUser) {
        return;
    }
    auto *sp = qobject_cast<QSpinBox *>(sender());
    if (!sp || sp->property("savedNum").toInt() == sp->value()) {
        return;
    }
    saveSectionRow(sp->property("sectionId").toInt());
}

void RQrMenuEditor::onSectionNameHyEditingFinished()
{
    if (mSectionsBusy || !mUser) {
        return;
    }
    auto *le = qobject_cast<QLineEdit *>(sender());
    if (!le || le->property("savedName").toString() == le->text().trimmed()) {
        return;
    }
    saveSectionRow(le->property("sectionId").toInt());
}

void RQrMenuEditor::onSectionNameRuEditingFinished()
{
    if (mSectionsBusy || !mUser) {
        return;
    }
    auto *le = qobject_cast<QLineEdit *>(sender());
    if (!le || le->property("savedName").toString() == le->text().trimmed()) {
        return;
    }
    saveSectionRow(le->property("sectionId").toInt());
}

void RQrMenuEditor::onSectionNameEnEditingFinished()
{
    if (mSectionsBusy || !mUser) {
        return;
    }
    auto *le = qobject_cast<QLineEdit *>(sender());
    if (!le || le->property("savedName").toString() == le->text().trimmed()) {
        return;
    }
    saveSectionRow(le->property("sectionId").toInt());
}

void RQrMenuEditor::onSectionOrderEditingFinished()
{
    if (mSectionsBusy || !mUser) {
        return;
    }
    auto *sp = qobject_cast<QSpinBox *>(sender());
    if (!sp || sp->property("savedOrder").toInt() == sp->value()) {
        return;
    }
    saveSectionRow(sp->property("sectionId").toInt());
}

void RQrMenuEditor::onSectionEnabledToggled(bool)
{
    auto *chk = qobject_cast<QCheckBox *>(sender());
    if (!chk || mSectionsBusy) {
        return;
    }
    saveSectionRow(chk->property("sectionId").toInt());
}

void RQrMenuEditor::onSectionShowInMenuToggled(bool)
{
    auto *chk = qobject_cast<QCheckBox *>(sender());
    if (!chk || mSectionsBusy) {
        return;
    }
    saveSectionRow(chk->property("sectionId").toInt());
}

void RQrMenuEditor::reloadGroups()
{
    if (!mUser) {
        return;
    }
    QJsonObject body;
    const int menuId = currentMenuId();
    if (menuId > 0) {
        body.insert(QStringLiteral("menu"), menuId);
    }
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/groups"),
                       mUser->mSessionKey, this, body,
                       [this](const QJsonObject &jo) {
        mGroups = jo.value(QStringLiteral("groups")).toArray();
        fillGroupsTable();
        fillGroupFilters();
        fillSourceList();
        fillPublishedList();
    });
}

void RQrMenuEditor::fillGroupsTable()
{
    mGroupsBusy = true;
    const QSignalBlocker block(ui->tblGroups);
    ui->tblGroups->setSortingEnabled(false);
    ui->tblGroups->setRowCount(0);
    for (const QJsonValue &v : mGroups) {
        const QJsonObject g = v.toObject();
        const int gid = g.value(QStringLiteral("f_id")).toVariant().toInt();
        const QString name = g.value(QStringLiteral("f_name")).toString();
        const QString layout = g.value(QStringLiteral("f_layout")).toString(QStringLiteral("grid")).toLower();
        const int published = g.value(QStringLiteral("f_published")).toVariant().toInt();
        const int dishes = g.value(QStringLiteral("f_dish_count")).toVariant().toInt();
        const int order = g.value(QStringLiteral("f_order")).toVariant().toInt();
        const int sectionId = g.value(QStringLiteral("f_qr_section")).toVariant().toInt();
        const int row = ui->tblGroups->rowCount();
        ui->tblGroups->insertRow(row);

        auto *ordItem = intItem(order < 0 ? 0 : order);
        ordItem->setData(kRoleGroupId, gid);
        ui->tblGroups->setItem(row, 0, ordItem);
        auto *spOrder = new QSpinBox(ui->tblGroups);
        spOrder->setRange(0, 9999);
        spOrder->setValue(order < 0 ? 0 : (order > 9999 ? 9999 : order));
        spOrder->setProperty("groupId", gid);
        spOrder->setProperty("savedOrder", spOrder->value());
        connect(spOrder, &QSpinBox::editingFinished, this, &RQrMenuEditor::onGroupOrderEditingFinished);
        ui->tblGroups->setCellWidget(row, 0, spOrder);

        ui->tblGroups->setItem(row, 1, textItem(QString()));
        auto *cbSec = new QComboBox(ui->tblGroups);
        cbSec->addItem(QStringLiteral("—"), 0);
        for (const QJsonValue &sv : mSections) {
            const QJsonObject s = sv.toObject();
            const int sid = s.value(QStringLiteral("f_id")).toVariant().toInt();
            const int snum = s.value(QStringLiteral("f_num")).toVariant().toInt();
            const QString sname = s.value(QStringLiteral("f_name")).toString();
            cbSec->addItem(QStringLiteral("%1 — %2").arg(snum).arg(sname), sid);
        }
        int secIdx = 0;
        for (int i = 0; i < cbSec->count(); ++i) {
            if (cbSec->itemData(i).toInt() == sectionId) {
                secIdx = i;
                break;
            }
        }
        cbSec->setCurrentIndex(secIdx);
        cbSec->setProperty("groupId", gid);
        cbSec->setProperty("savedSection", sectionId);
        connect(cbSec, QOverload<int>::of(&QComboBox::currentIndexChanged),
                this, &RQrMenuEditor::onGroupSectionChanged);
        ui->tblGroups->setCellWidget(row, 1, cbSec);

        ui->tblGroups->setItem(row, 2, textItem(name));
        ui->tblGroups->setItem(row, 3, textItem(QStringLiteral("%1/%2").arg(published).arg(dishes)));

        ui->tblGroups->setItem(row, 4, textItem(QString()));
        auto *sw = new QCheckBox(ui->tblGroups);
        sw->setToolTip(tr("Checked: list without photos. Unchecked: photo grid."));
        sw->setChecked(layout == QLatin1String("list"));
        sw->setProperty("groupId", gid);
        connect(sw, &QCheckBox::toggled, this, &RQrMenuEditor::onGroupLayoutToggled);
        ui->tblGroups->setCellWidget(row, 4, sw);
    }
    ui->tblGroups->setSortingEnabled(true);
    mGroupsBusy = false;
}

void RQrMenuEditor::onGroupOrderEditingFinished()
{
    if (mGroupsBusy || !mUser) {
        return;
    }
    auto *sp = qobject_cast<QSpinBox *>(sender());
    if (!sp) {
        return;
    }
    const int groupId = sp->property("groupId").toInt();
    const int order = sp->value();
    if (groupId <= 0) {
        return;
    }
    if (sp->property("savedOrder").toInt() == order) {
        return;
    }
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/set-group-order"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("group"), groupId},
                        {QStringLiteral("order"), order}},
                       [this, sp, order](const QJsonObject &) {
        sp->setProperty("savedOrder", order);
        setStatus(tr("Group order → %1").arg(order));
        reloadGroups();
    });
}

void RQrMenuEditor::onGroupSectionChanged(int)
{
    if (mGroupsBusy || !mUser) {
        return;
    }
    auto *cb = qobject_cast<QComboBox *>(sender());
    if (!cb) {
        return;
    }
    const int groupId = cb->property("groupId").toInt();
    const int sectionId = cb->currentData().toInt();
    if (groupId <= 0) {
        return;
    }
    if (cb->property("savedSection").toInt() == sectionId) {
        return;
    }
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/set-group-section"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("group"), groupId},
                        {QStringLiteral("section"), sectionId}},
                       [this, cb, sectionId](const QJsonObject &) {
        cb->setProperty("savedSection", sectionId);
        setStatus(tr("Group section saved"));
        reloadGroups();
    });
}

void RQrMenuEditor::onGroupLayoutToggled(bool checked)
{
    if (mGroupsBusy || !mUser) {
        return;
    }
    auto *sw = qobject_cast<QCheckBox *>(sender());
    if (!sw) {
        return;
    }
    const int groupId = sw->property("groupId").toInt();
    if (groupId <= 0) {
        return;
    }
    const QString layout = checked ? QStringLiteral("list") : QStringLiteral("grid");
    QJsonArray next;
    for (const QJsonValue &v : mGroups) {
        QJsonObject g = v.toObject();
        if (g.value(QStringLiteral("f_id")).toVariant().toInt() == groupId) {
            g.insert(QStringLiteral("f_layout"), layout);
        }
        next.append(g);
    }
    mGroups = next;

    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/set-group-layout"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("group"), groupId},
                        {QStringLiteral("layout"), layout}},
                       [this, layout](const QJsonObject &) {
        setStatus(tr("Group layout → %1").arg(layout));
        reloadGroups();
        reloadPublished();
    });
}

void RQrMenuEditor::reloadSource()
{
    if (!mUser) {
        return;
    }
    const int menuId = currentMenuId();
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/source"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("menu"), menuId}},
                       [this](const QJsonObject &jo) {
        const QJsonArray menus = jo.value(QStringLiteral("menus")).toArray();
        if (ui->cbMenu->count() == 0 && !menus.isEmpty()) {
            QSignalBlocker blocker(ui->cbMenu);
            for (const QJsonValue &v : menus) {
                const QJsonObject m = v.toObject();
                ui->cbMenu->addItem(m.value(QStringLiteral("f_name")).toString(),
                                    m.value(QStringLiteral("f_id")).toInt());
            }
            const int want = jo.value(QStringLiteral("menu_id")).toInt();
            for (int i = 0; i < ui->cbMenu->count(); ++i) {
                if (ui->cbMenu->itemData(i).toInt() == want) {
                    ui->cbMenu->setCurrentIndex(i);
                    break;
                }
            }
        }
        mSourceDishes = jo.value(QStringLiteral("dishes")).toArray();
        fillSourceList();
        if (currentMenuId() > 0 && mGroups.isEmpty()) {
            reloadGroups();
        }
    });
}

void RQrMenuEditor::fillSourceList()
{
    const int groupFilter = sourceGroupFilter();
    const QString search = sourceSearchText();
    const QSignalBlocker block(ui->tblSource);
    ui->tblSource->setSortingEnabled(false);
    ui->tblSource->setRowCount(0);
    int shown = 0;
    for (const QJsonValue &v : mSourceDishes) {
        const QJsonObject d = v.toObject();
        if (d.value(QStringLiteral("f_published")).toInt() == 1
            || d.value(QStringLiteral("f_published")).toString() == QStringLiteral("1")) {
            continue;
        }
        const int gid = d.value(QStringLiteral("f_group")).toVariant().toInt();
        if (groupFilter > 0 && gid != groupFilter) {
            continue;
        }
        const QString groupName = d.value(QStringLiteral("f_group_name")).toString();
        const QString dishName = d.value(QStringLiteral("f_name")).toString();
        if (!search.isEmpty()
            && !textMatchesSearch(dishName, search)
            && !textMatchesSearch(groupName, search)) {
            continue;
        }
        const int dishId = d.value(QStringLiteral("f_dish")).toVariant().toInt();
        const double price = jsonPrice(d.value(QStringLiteral("f_price")));

        const int row = ui->tblSource->rowCount();
        ui->tblSource->insertRow(row);

        auto *groupItem = textItem(groupName);
        groupItem->setData(kRoleDishId, dishId);
        groupItem->setData(kRolePrice, price);
        groupItem->setData(kRoleDishGroupId, gid);
        ui->tblSource->setItem(row, 0, groupItem);
        ui->tblSource->setItem(row, 1, textItem(dishName));
        ui->tblSource->setItem(row, 2, numberItem(price));
        ++shown;
    }
    ui->tblSource->setSortingEnabled(true);
    setStatus(tr("Unpublished: %1").arg(shown));
}

QList<int> RQrMenuEditor::selectedSourceRows() const
{
    QSet<int> rows;
    const auto indexes = ui->tblSource->selectionModel()->selectedRows();
    for (const QModelIndex &ix : indexes) {
        rows.insert(ix.row());
    }
    return QList<int>(rows.constBegin(), rows.constEnd());
}

void RQrMenuEditor::reloadPublished()
{
    if (!mUser) {
        return;
    }
    // Right panel = entire QR catalog. Source menu combo only affects left "add from".
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/list"),
                       mUser->mSessionKey, this, QJsonObject{},
                       [this](const QJsonObject &jo) {
        mPublished = jo.value(QStringLiteral("items")).toArray();
        fillPublishedList();
    });
}

QList<int> RQrMenuEditor::selectedPublishedRows() const
{
    QSet<int> rows;
    const auto indexes = ui->tblPublished->selectionModel()->selectedRows();
    for (const QModelIndex &ix : indexes) {
        rows.insert(ix.row());
    }
    return QList<int>(rows.constBegin(), rows.constEnd());
}

int RQrMenuEditor::publishedQrId(int row) const
{
    if (row < 0 || row >= ui->tblPublished->rowCount()) {
        return 0;
    }
    QTableWidgetItem *it = ui->tblPublished->item(row, 0);
    return it ? it->data(kRoleQrId).toInt() : 0;
}

int RQrMenuEditor::publishedDishId(int row) const
{
    if (row < 0 || row >= ui->tblPublished->rowCount()) {
        return 0;
    }
    QTableWidgetItem *it = ui->tblPublished->item(row, 0);
    return it ? it->data(kRolePublishedDishId).toInt() : 0;
}

void RQrMenuEditor::fillPublishedList()
{
    const int groupFilter = publishedGroupFilter();
    const QString search = publishedSearchText();
    mPublishedBusy = true;
    const QSignalBlocker block(ui->tblPublished);
    ui->tblPublished->setSortingEnabled(false);
    ui->tblPublished->setRowCount(0);
    clearPreview();
    int row = 0;
    for (const QJsonValue &v : mPublished) {
        const QJsonObject d = v.toObject();
        const int gid = d.value(QStringLiteral("f_group")).toVariant().toInt();
        if (groupFilter > 0 && gid != groupFilter) {
            continue;
        }
        const QString menuName = d.value(QStringLiteral("f_menu_name")).toString();
        const QString groupName = d.value(QStringLiteral("f_group_name")).toString();
        const QString dishName = d.value(QStringLiteral("f_goods_name")).toString();
        if (!search.isEmpty()
            && !textMatchesSearch(dishName, search)
            && !textMatchesSearch(groupName, search)
            && !textMatchesSearch(menuName, search)) {
            continue;
        }
        const int qrId = d.value(QStringLiteral("f_id")).toVariant().toInt();
        const int dishId = d.value(QStringLiteral("f_dish")).toVariant().toInt();
        const int queue = d.value(QStringLiteral("f_queue")).toVariant().toInt();
        const double price = jsonPrice(d.value(QStringLiteral("f_price")));
        const bool hasImg = !d.value(QStringLiteral("f_image_jpeg")).toString().isEmpty()
                            || !d.value(QStringLiteral("f_image_webp")).toString().isEmpty();

        ui->tblPublished->insertRow(row);
        auto *queueItem = intItem(queue < 0 ? 0 : queue);
        queueItem->setData(kRoleQrId, qrId);
        queueItem->setData(kRolePublishedDishId, dishId);
        queueItem->setFlags(queueItem->flags() & ~Qt::ItemIsEditable);
        ui->tblPublished->setItem(row, 0, queueItem);

        auto *sp = new QSpinBox(ui->tblPublished);
        sp->setRange(0, 9999);
        sp->setValue(queue < 0 ? 0 : (queue > 9999 ? 9999 : queue));
        sp->setToolTip(tr("Sort position in QR menu (lower = first)"));
        sp->setProperty("qrId", qrId);
        sp->setProperty("savedQueue", sp->value());
        connect(sp, &QSpinBox::editingFinished, this, &RQrMenuEditor::onDishOrderEditingFinished);
        ui->tblPublished->setCellWidget(row, 0, sp);

        ui->tblPublished->setItem(row, 1, textItem(menuName));
        ui->tblPublished->setItem(row, 2, textItem(groupName));
        ui->tblPublished->setItem(row, 3, textItem(dishName));
        ui->tblPublished->setItem(row, 4, numberItem(price));
        ui->tblPublished->setItem(row, 5, textItem(hasImg ? QStringLiteral("yes") : QString()));
        ++row;
    }
    ui->tblPublished->setSortingEnabled(true);
    mPublishedBusy = false;
}

void RQrMenuEditor::onDishOrderEditingFinished()
{
    if (mPublishedBusy || !mUser) {
        return;
    }
    auto *sp = qobject_cast<QSpinBox *>(sender());
    if (!sp) {
        return;
    }
    const int qrId = sp->property("qrId").toInt();
    const int queue = sp->value();
    if (qrId <= 0) {
        return;
    }
    if (sp->property("savedQueue").toInt() == queue) {
        return;
    }
    NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/update"),
                       mUser->mSessionKey, this,
                       {{QStringLiteral("id"), qrId},
                        {QStringLiteral("queue"), queue}},
                       [this, queue](const QJsonObject &) {
        setStatus(tr("Dish order → %1").arg(queue));
        reloadPublished();
    });
}

void RQrMenuEditor::onPublishedCellDoubleClicked(int row, int column)
{
    Q_UNUSED(column)
    if (row < 0) {
        return;
    }
    ui->tblPublished->selectRow(row);
    openSelectedGoods();
}

void RQrMenuEditor::onBlockItemCellDoubleClicked(int row, int column)
{
    Q_UNUSED(column)
    if (row < 0 || mBlockItemsBusy) {
        return;
    }
    QTableWidgetItem *kindItem = ui->tblBlockItems->item(row, 0);
    if (!kindItem) {
        return;
    }
    const QString kind = kindItem->text().trimmed().toLower();
    if (kind != QStringLiteral("dish")) {
        return;
    }
    int dishId = kindItem->data(kRoleBlockItemDishId).toInt();
    if (dishId <= 0) {
        QTableWidgetItem *dishItem = ui->tblBlockItems->item(row, 4);
        dishId = dishItem ? dishItem->data(kRoleBlockItemDishId).toInt() : 0;
    }
    if (dishId <= 0) {
        C5Message::error(tr("Dish id missing"));
        return;
    }
    ui->tblBlockItems->selectRow(row);
    auto *ep = new CE5Goods();
    C5Editor *e = C5Editor::createEditor(mUser, ep, dishId);
    QList<QMap<QString, QVariant> > data;
    e->getResult(data);
    delete e;
    reloadBlocks();
    reloadPublished();
}

void RQrMenuEditor::addSelected()
{
    const QList<int> rows = selectedSourceRows();
    if (rows.isEmpty()) {
        return;
    }
    const int menuId = currentMenuId();
    auto pending = QSharedPointer<int>::create(rows.size());
    for (int row : rows) {
        QTableWidgetItem *item = ui->tblSource->item(row, 0);
        if (!item) {
            if (--(*pending) <= 0) {
                reloadAll();
            }
            continue;
        }
        const int dish = item->data(kRoleDishId).toInt();
        const int gid = item->data(kRoleDishGroupId).toInt();
        const QString layout = groupLayout(gid);
        // Price comes from c_menu on the server — do not send a QR-local price.
        QJsonObject body{
            {QStringLiteral("menu"), menuId},
            {QStringLiteral("dish"), dish},
            {QStringLiteral("layout"), layout},
        };
        NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/add"),
                           mUser->mSessionKey, this, body,
                           [this, pending](const QJsonObject &) {
            if (--(*pending) <= 0) {
                reloadAll();
            }
        });
    }
}

void RQrMenuEditor::removeSelected()
{
    const QList<int> rows = selectedPublishedRows();
    if (rows.isEmpty()) {
        return;
    }
    auto pending = QSharedPointer<int>::create(rows.size());
    for (int row : rows) {
        const int id = publishedQrId(row);
        if (id <= 0) {
            if (--(*pending) <= 0) {
                reloadAll();
            }
            continue;
        }
        NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/remove"),
                           mUser->mSessionKey, this,
                           {{QStringLiteral("id"), id}},
                           [this, pending](const QJsonObject &) {
            if (--(*pending) <= 0) {
                reloadAll();
            }
        });
    }
}

void RQrMenuEditor::clearPreview()
{
    ui->lbPreview->setPixmap(QPixmap());
    ui->lbPreview->setText(tr("No photo"));
}

void RQrMenuEditor::showPreview(const QByteArray &jpegBytes)
{
    QPixmap pm;
    if (!pm.loadFromData(jpegBytes, "JPG") && !pm.loadFromData(jpegBytes)) {
        ui->lbPreview->setText(tr("Cannot show photo"));
        return;
    }
    const QSize box = ui->lbPreview->size();
    const int w = qMax(120, box.width() - 8);
    const int h = qMax(160, box.height() - 8);
    ui->lbPreview->setPixmap(pm.scaled(w, h, Qt::KeepAspectRatio, Qt::SmoothTransformation));
    ui->lbPreview->setText(QString());
}

void RQrMenuEditor::onPublishedSelectionChanged()
{
    loadPreviewForSelection(false);
}

void RQrMenuEditor::viewPhoto()
{
    const QList<int> rows = selectedPublishedRows();
    if (rows.isEmpty()) {
        C5Message::error(tr("Select a published dish"));
        return;
    }
    const int row = rows.first();
    const int qrId = publishedQrId(row);
    if (qrId <= 0) {
        return;
    }
    QString title;
    if (QTableWidgetItem *nameItem = ui->tblPublished->item(row, 3)) {
        title = nameItem->text();
    }
    if (DlgQrMenuPhoto::edit(mUser, qrId, title, this)) {
        setStatus(tr("Photo updated"));
        reloadPublished();
        loadPreviewForSelection(false);
    } else {
        loadPreviewForSelection(false);
    }
}

void RQrMenuEditor::openSelectedGoods()
{
    const QList<int> rows = selectedPublishedRows();
    if (rows.isEmpty()) {
        C5Message::error(tr("Select a published dish"));
        return;
    }
    const int dishId = publishedDishId(rows.first());
    if (dishId <= 0) {
        C5Message::error(tr("Dish id missing"));
        return;
    }
    auto *ep = new CE5Goods();
    C5Editor *e = C5Editor::createEditor(mUser, ep, dishId);
    QList<QMap<QString, QVariant>> data;
    e->getResult(data);
    delete e;
    reloadPublished();
}

void RQrMenuEditor::createNewGoods()
{
    if (!mUser) {
        return;
    }
    auto *ep = new CE5Goods();
    C5Editor *e = C5Editor::createEditor(mUser, ep, 0);
    QList<QMap<QString, QVariant>> data;
    if (e->getResult(data)) {
        setStatus(tr("Goods saved — enable it in the source menu, then Add >>"));
        reloadAll();
    }
    delete e;
}

void RQrMenuEditor::onPublishedContextMenu(const QPoint &pos)
{
    const QModelIndex ix = ui->tblPublished->indexAt(pos);
    if (ix.isValid()) {
        ui->tblPublished->selectRow(ix.row());
    }
    if (selectedPublishedRows().isEmpty()) {
        return;
    }
    QMenu menu(this);
    menu.addAction(tr("Photo…"), this, &RQrMenuEditor::viewPhoto);
    menu.addSeparator();
    menu.addAction(tr("Edit goods"), this, &RQrMenuEditor::openSelectedGoods);
    menu.exec(ui->tblPublished->viewport()->mapToGlobal(pos));
}

void RQrMenuEditor::loadPreviewForSelection(bool /*fullSizeDialog*/)
{
    if (!mUser) {
        ++mPreviewRequestId;
        clearPreview();
        return;
    }
    const QList<int> rows = selectedPublishedRows();
    if (rows.isEmpty()) {
        ++mPreviewRequestId;
        clearPreview();
        return;
    }
    const int id = publishedQrId(rows.first());
    if (id <= 0) {
        ++mPreviewRequestId;
        clearPreview();
        return;
    }
    ui->lbPreview->setText(tr("Loading…"));
    ui->lbPreview->setPixmap(QPixmap());
    const int req = ++mPreviewRequestId;
    QPointer<RQrMenuEditor> self(this);
    // Background load: no progress dialog; stale replies ignored via mPreviewRequestId.
    NInterface::query(QStringLiteral("/engine/v2/officen/qrmenu/image"),
                      mUser->mSessionKey, this,
                      {{QStringLiteral("id"), id},
                       {QStringLiteral("full"), 0}},
                      [self, req](const QJsonObject &jo) {
        if (!self || req != self->mPreviewRequestId) {
            return;
        }
        if (jo.value(QStringLiteral("has_image")).toInt() != 1
            && jo.value(QStringLiteral("has_image")).toString() != QStringLiteral("1")) {
            self->clearPreview();
            return;
        }
        const QByteArray bytes = QByteArray::fromBase64(
            jo.value(QStringLiteral("image_base64")).toString().toLatin1());
        if (bytes.isEmpty()) {
            self->clearPreview();
            return;
        }
        self->showPreview(bytes);
    },
    [](const QJsonObject &) {
        // Silent: do not block UI with error boxes while browsing rows.
        return true;
    },
    false);
}

void RQrMenuEditor::changePhoto()
{
    viewPhoto();
}

void RQrMenuEditor::clearPhoto()
{
    const QList<int> rows = selectedPublishedRows();
    if (rows.isEmpty()) {
        C5Message::error(tr("Select a published dish"));
        return;
    }
    if (C5Message::question(tr("Remove photo?")) != QDialog::Accepted) {
        return;
    }
    auto pending = QSharedPointer<int>::create(rows.size());
    for (int row : rows) {
        const int id = publishedQrId(row);
        if (id <= 0) {
            if (--(*pending) <= 0) {
                reloadPublished();
            }
            continue;
        }
        NInterface::query1(QStringLiteral("/engine/v2/officen/qrmenu/clear-image"),
                           mUser->mSessionKey, this,
                           {{QStringLiteral("id"), id}},
                           [this, pending](const QJsonObject &) {
            if (--(*pending) <= 0) {
                setStatus(tr("Photo cleared"));
                reloadPublished();
            }
        });
    }
}
