#include "c5storebarcode.h"
#include "ui_c5storebarcode.h"
#include "barcode.h"
#include "barcode5.h"
#include "c5storebarcodelist.h"
#include "c5lineedit.h"
#include "c5checkbox.h"
#include "dlgselectcurrency.h"
#include "c5database.h"
#include "c5config.h"
#include "QRCodeGenerator.h"
#include <QPainter>
#include <QDebug>
#include <QGraphicsScene>
#include <QGraphicsTextItem>
#include <QTextOption>
#include "jsons.h"
#include "ean8generator.h"
#include <QDebug>
#include <QImage>

C5StoreBarcode::C5StoreBarcode(QWidget *parent) :
    C5Widget(parent),
    ui(new Ui::C5StoreBarcode)
{
    ui->setupUi(this);
    fIconName = ":/barcode.png";
    fLabel = tr("Barcode print");
    ui->tbl->setColumnWidths(ui->tbl->columnCount(), 300, 300, 80, 30, 80, 200, 100);
}

C5StoreBarcode::~C5StoreBarcode()
{
    delete ui;
}

void C5StoreBarcode::addRow(const QString &name, const QString &barcode, int qty, int curr, const QString &sizes)
{
    if(qty == 0) {
        return;
    }

    if(curr == 0) {
        curr = __c5config.getValue(param_default_currency).toInt();
    }

    int row = ui->tbl->rowCount();
    ui->tbl->setRowCount(row + 1);
    ui->tbl->setString(row, 0, name);
    ui->tbl->setString(row, 1, barcode);
    ui->tbl->createLineEdit(row, 2)->setInteger(qty);
    ui->tbl->createCheckbox(row, 3)->setChecked(true);
    C5Database db;
    db[":f_scancode"] = barcode;
    db[":f_currency"] = curr;
    db.exec("select c.*, gpr.f_price1 "
            "from c_goods c "
            "left join c_goods_prices gpr on gpr.f_goods=c.f_id "
            "where f_scancode=:f_scancode and gpr.f_currency=:f_currency");

    if(db.nextRow()) {
        ui->tbl->setDouble(row, 4, db.getDouble("f_price1"));
        ui->tbl->setString(row, 5, db.getString("f_description"));
        ui->tbl->setString(row, 7, db.getString("f_weblink"));
        ui->tbl->setString(row, 8, sizes.right(sizes.length() - 3));
    } else {
        ui->tbl->setDouble(row, 4, 0);
        ui->tbl->setString(row, 5, "");
        ui->tbl->setString(row, 7, "");
        ui->tbl->setString(row, 8, "");
    }
}

QToolBar* C5StoreBarcode::toolBar()
{
    if(!fToolBar) {
        QList<ToolBarButtons> btn;
        btn << tbFilter;
        createStandartToolbar(btn);
        fToolBar->addAction(QIcon(":/print_description.png"), tr("Print\nscancodes"), this, SLOT(print()));
        fToolBar->addAction(QIcon(":/print_description.png"), tr("Print\nscancodes 2"), this, SLOT(print2()));
        fToolBar->addAction(QIcon(":/print_description.png"), tr("Print\ndescriptions"), this, SLOT(printDescriptions()));
        fToolBar->addAction(QIcon(":/show_list.png"), tr("Set list"), this, SLOT(setList()));
        fToolBar->addAction(QIcon(":/show_list.png"), tr("1"), this, SLOT(setQtyToOne()));
    }

    return fToolBar;
}

//ILLURE VERSION
bool C5StoreBarcode::printOneBarcodeIllure(const QString &code, const QString &price, const QString &class1,
        const QString &name, QPrintDialog &pd)
{
    QPrinter *printer = pd.printer();
    QString printerName = pd.printer()->printerName();
    QPageSize pageSize(QSizeF(30, 20), QPageSize::Millimeter, "20x30mm");
    QPageLayout layout(pageSize, QPageLayout::Portrait, QMarginsF(0, 0, 0, 0));
    printer->setPageLayout(layout);
    printer->setFullPage(true);
    printer->setOutputFormat(QPrinter::NativeFormat);
    QPainter p(printer);
    Ean8Generator e8;
    QImage img = e8.generate(code, 50);
    QFont f(__c5config.getValue(param_app_font_family), 25, QFont::Normal);
    // QPixmap pix = QPixmap::fromImage(img);
    // p.save();
    p.scale(printer->logicalDpiX() / 25.4, printer->logicalDpiY() / 25.4);
    //p.drawPixmap(QRectF(4, 7, 25, 10), pix, pix.rect());
    int levelIndex = 1;
    int versionIndex = 0;
    bool bExtent = true;
    int maskIndex = -1;
    QString encodeString = QString("%1").arg(code);
    CQR_Encode qrEncode;
    bool successfulEncoding = qrEncode.EncodeData(levelIndex, versionIndex, bExtent, maskIndex,
                              encodeString.toUtf8().data());

    if(!successfulEncoding) {
        //            fLog.append("Cannot encode qr image");
    }

    int qrImageSize = qrEncode.m_nSymbleSize;
    int encodeImageSize = qrImageSize + (QR_MARGIN * 2);
    QImage encodeImage(encodeImageSize, encodeImageSize, QImage::Format_Mono);
    encodeImage.fill(1);

    for(int i = 0; i < qrImageSize; i++) {
        for(int j = 0; j < qrImageSize; j++) {
            if(qrEncode.m_byModuleData[i][j]) {
                encodeImage.setPixel(i + QR_MARGIN, j + QR_MARGIN, 0);
            }
        }
    }

    QPixmap pix = QPixmap::fromImage(encodeImage);
    pix = pix.scaled(300, 300);
    p.drawPixmap(QRect(4, 7, 15, 15), pix, pix.rect());
    p.restore();
    //p.drawPixmap(10, 30, 120, 80, pix);
    p.setFont(f);
    QTextOption to;
    to.setWrapMode(QTextOption::WordWrap);
    f.setPointSize(7);
    f.setBold(true);
    p.setFont(f);
    f.setPointSize(8);
    p.setFont(f);
    QString newCode = code;
    newCode.insert(7, " ");
    newCode.insert(4, " ");
    // p.drawText( 10, 25, QString("%1").arg(newCode));
    // p.drawText(10, 95, QString("%1").arg(name));
    return printer->printerState() != QPrinter::Error;
}

//SAMO XANUT VERSION

bool C5StoreBarcode::printOneBarcode(const QString &code, const QString &price, const QString &class1,
                                     const QString &name, QPrintDialog &pd)
{
    QPrinter printer(QPrinter::HighResolution);
    printer.setPrinterName(pd.printer()->printerName());
    printer.setPageOrientation(pd.printer()->pageLayout().orientation());
    QSizeF szf = printer.pageLayout().pageSize().size(QPageSize::Millimeter);
    // szf = pd.printer()->pageSizeMM();
    //szf.setWidth(400);
    //    szf.setHeight(20);
    //printer.pageLayout().setPageSize(szf);
    //    printer.setResolution(pd.printer()->resolution());
    QPageSize ps = printer.pageLayout().pageSize();
    ps = pd.printer()->pageLayout().pageSize();
    printer.setPageSize(ps);
    QPainter p(&printer);
    Barcode93 b;
    //bool r = b.Encode93(code.toLatin1().data());
    BarcodeEan13 e13;
    //bool r_e13 = e13.EncodeEan13(code.toLatin1().data());
    QFont f(__c5config.getValue(param_app_font_family), 25, QFont::Normal);
    int levelIndex = 1;
    int versionIndex = 0;
    bool bExtent = true;
    int maskIndex = -1;
    QString encodeString = QString("%1").arg(code);
    CQR_Encode qrEncode;
    bool successfulEncoding = qrEncode.EncodeData(levelIndex, versionIndex, bExtent, maskIndex,
                              encodeString.toUtf8().data());

    if(!successfulEncoding) {
        //            fLog.append("Cannot encode qr image");
    }

    int qrImageSize = qrEncode.m_nSymbleSize;
    int encodeImageSize = qrImageSize + (QR_MARGIN * 2);
    QImage encodeImage(encodeImageSize, encodeImageSize, QImage::Format_Mono);
    encodeImage.fill(1);

    for(int i = 0; i < qrImageSize; i++) {
        for(int j = 0; j < qrImageSize; j++) {
            if(qrEncode.m_byModuleData[i][j]) {
                encodeImage.setPixel(i + QR_MARGIN, j + QR_MARGIN, 0);
            }
        }
    }

    QPixmap pix = QPixmap::fromImage(encodeImage);
    pix = pix.scaled(300, 300);
    p.drawPixmap(180, 80, 120, 120, pix);
    p.setFont(f);
    qreal plen = 2;
    QTextOption to;
    to.setWrapMode(QTextOption::WordWrap);
    f.setPointSize(7);
    f.setBold(true);
    p.setFont(f);
    p.drawText(QRectF(10, 10, 300, 80), name, to);
    //b.DrawBarcode(p, 5, 85, 70, 130, plen);
    f.setPointSize(8);
    p.setFont(f);
    p.drawText(10, 185, code);
    p.drawText(10, 155, QString("%1: %2").arg(tr("Price"), price));
    return printer.printerState() != QPrinter::Error;
}

bool C5StoreBarcode::printOneBarcode60x30(const QString &code, const QString &price, const QString &name,
        QPrintDialog &pd)
{
    QPrinter *printer = pd.printer();
    if(!printer) {
        return false;
    }

    const QString barcode = code.trimmed();
    const qreal pageW = 60.0;
    const qreal pageH = 30.0;
    QPageSize pageSize(QSizeF(pageW, pageH), QPageSize::Millimeter, QStringLiteral("60x30mm"));
    QPageLayout layout(pageSize, QPageLayout::Portrait, QMarginsF(0, 0, 0, 0));
    printer->setPageLayout(layout);
    printer->setFullPage(true);
    printer->setOutputFormat(QPrinter::NativeFormat);

    QPainter p(printer);
    if(!p.isActive()) {
        return false;
    }

    // Work in millimeters.
    p.scale(printer->logicalDpiX() / 25.4, printer->logicalDpiY() / 25.4);

    const QString fontFamily = currentLabelFontFamily();
    QFont f(fontFamily);

    // Top: name. Price + "դր." is one centered line at the bottom.
    // After scale-to-mm, use pixelSize so "3" = 3 mm (pointSize would be scaled again).
    const qreal margin = 1.2;
    const qreal topY = 0.8;
    const qreal topH = 10.0;
    const qreal nameX = margin + 2.0;
    const qreal nameW = pageW - nameX - margin;

    f.setPixelSize(3);
    f.setBold(true);
    p.setFont(f);
    QTextOption nameOpt;
    nameOpt.setWrapMode(QTextOption::WordWrap);
    nameOpt.setAlignment(Qt::AlignLeft | Qt::AlignTop);
    {
        const qreal s = 0.9; // −10%
        p.save();
        p.scale(s, s);
        p.drawText(QRectF(nameX / s, topY / s, nameW / s, topH / s),
                   name.trimmed(), nameOpt);
        p.restore();
    }

    // Bottom line: price and դր. on one centered row. Bars are shortened to free this band.
    const qreal priceH = 6.0;
    const qreal priceY = pageH - priceH - 0.3;

    // Barcode + code digits above the price line.
    // DrawBarcode(..., iY0, iY10, iY11, ...) uses iY10/iY11 as bar HEIGHT, not bottom Y.
    if(!barcode.isEmpty()) {
        Barcode128 bc;
        const QByteArray raw = barcode.toLatin1();
        bool allDigits = true;
        for(QChar ch : barcode) {
            if(!ch.isDigit()) {
                allDigits = false;
                break;
            }
        }
        bool ok = false;
        if(allDigits && barcode.length() % 2 == 0) {
            ok = bc.Encode128C(raw.constData());
        }
        if(!ok) {
            ok = bc.Encode128B(raw.constData());
        }
        const qreal barTop = 11.0;
        const qreal barH = 12.0 / 1.5;
        if(ok && bc.GetEncodeLength() > 0) {
            const qreal availW = pageW - margin * 2;
            qreal penW = availW / bc.GetEncodeLength();
            penW = qBound(0.20, penW, 0.45);
            const qreal usedW = bc.GetEncodeLength() * penW;
            const qreal x0 = (pageW - usedW) / 2.0;
            bc.DrawBarcode(p, x0, barTop, barH, barH, penW);
        }

        f.setPixelSize(3);
        f.setBold(false);
        p.setFont(f);
        const qreal codeY = barTop + barH + 0.3;
        const qreal codeH = qMax(3.0, priceY - codeY - 0.2);
        p.drawText(QRectF(margin, codeY, pageW - margin * 2, codeH),
                   barcode,
                   Qt::AlignHCenter | Qt::AlignTop);
    }

    f.setPixelSize(3);
    f.setBold(true);
    p.setFont(f);
    {
        const qreal s = 0.9 * 1.3 * 1.5;
        const QString priceText = QStringLiteral("%1 դր.").arg(price.trimmed());
        p.save();
        p.scale(s, s);
        p.drawText(QRectF(margin / s, priceY / s, (pageW - margin * 2) / s, priceH / s),
                   int(Qt::AlignHCenter | Qt::AlignVCenter | Qt::TextDontClip),
                   priceText);
        p.restore();
    }

    return printer->printerState() != QPrinter::Error;
}

QString C5StoreBarcode::currentLabelTemplateId()
{
    const QString id = __c5config.getRegValue(QStringLiteral("barcode_label_template"),
                                              QString::fromLatin1(kTemplate60x30)).toString().trimmed();
    if(id == QLatin1String(kTemplate57x30Qr)) {
        return QString::fromLatin1(kTemplate57x30Qr);
    }
    return QString::fromLatin1(kTemplate60x30);
}

void C5StoreBarcode::setCurrentLabelTemplateId(const QString &id)
{
    if(id == QLatin1String(kTemplate57x30Qr)) {
        __c5config.setRegValue(QStringLiteral("barcode_label_template"), QString::fromLatin1(kTemplate57x30Qr));
    } else {
        __c5config.setRegValue(QStringLiteral("barcode_label_template"), QString::fromLatin1(kTemplate60x30));
    }
}

QString C5StoreBarcode::currentLabelFontFamily()
{
    const QString appFont = __c5config.getValue(param_app_font_family).trimmed();
    const QString family = __c5config.getRegValue(QStringLiteral("barcode_label_font_family"),
                                                  appFont).toString().trimmed();
    return family.isEmpty() ? appFont : family;
}

void C5StoreBarcode::setCurrentLabelFontFamily(const QString &family)
{
    const QString normalized = family.trimmed();
    if(!normalized.isEmpty()) {
        __c5config.setRegValue(QStringLiteral("barcode_label_font_family"), normalized);
    }
}

QString C5StoreBarcode::configShopName()
{
    C5Database db;
    db[":f_id"] = 1;
    db.exec("select f_config from sys_json_config where f_id=:f_id");

    if(db.nextRow()) {
        return __strjson(db.getString("f_config"))["companyname"].toString();
    }

    return QString();
}

bool C5StoreBarcode::printSelected(const QString &code, const QString &price, const QString &name, QPrintDialog &pd)
{
    if(currentLabelTemplateId() == QLatin1String(kTemplate57x30Qr)) {
        return printOneBarcode57x30Qr(code, price, name, pd);
    }
    return printOneBarcode60x30(code, price, name, pd);
}

bool C5StoreBarcode::printOneBarcode57x30Qr(const QString &code, const QString &price, const QString &name,
        QPrintDialog &pd)
{
    QPrinter *printer = pd.printer();
    if(!printer) {
        return false;
    }

    const QString barcode = code.trimmed();
    const qreal pageW = 57.0;
    const qreal pageH = 30.0;
    QPageSize pageSize(QSizeF(pageW, pageH), QPageSize::Millimeter, QStringLiteral("57x30mm"));
    QPageLayout layout(pageSize, QPageLayout::Portrait, QMarginsF(0, 0, 0, 0));
    printer->setPageLayout(layout);
    printer->setFullPage(true);
    printer->setOutputFormat(QPrinter::NativeFormat);

    QPainter p(printer);
    if(!p.isActive()) {
        return false;
    }
    p.scale(printer->logicalDpiX() / 25.4, printer->logicalDpiY() / 25.4);

    const QString fontFamily = currentLabelFontFamily();
    QFont f(fontFamily);

    const qreal margin = 1.2;
    const qreal qrSize = 20.0;
    const qreal qrGap = 1.0;
    const qreal textW = pageW - margin * 2 - qrSize - qrGap;
    const qreal topY = 1.0;

    // QR on the right edge (barcode payload). Modules are painted as rectangles:
    // scaling a mono QImage down to label size destroys module edges and scanners fail.
    if(!barcode.isEmpty()) {
        CQR_Encode qrEncode;
        QByteArray payload = barcode.toUtf8();
        if(qrEncode.EncodeData(QR_LEVEL_M, 0, true, -1, payload.data())) {
            const int modules = qrEncode.m_nSymbleSize;
            const int total = modules + QR_MARGIN * 2;
            const qreal module = qrSize / total;
            const qreal qrX = pageW - margin - qrSize;
            const qreal qrY = (pageH - qrSize) / 2.0 + 2.5;
            p.save();
            p.setRenderHint(QPainter::Antialiasing, false);
            p.setPen(Qt::NoPen);
            p.setBrush(Qt::white);
            p.drawRect(QRectF(qrX, qrY, qrSize, qrSize));
            p.setBrush(Qt::black);

            // Merge neighbour dark modules into a single rectangle to avoid seams.
            for(int y = 0; y < modules; ++y) {
                int runStart = -1;
                for(int x = 0; x <= modules; ++x) {
                    const bool dark = x < modules && qrEncode.m_byModuleData[x][y];
                    if(dark && runStart < 0) {
                        runStart = x;
                    } else if(!dark && runStart >= 0) {
                        p.drawRect(QRectF(qrX + (QR_MARGIN + runStart) * module,
                                          qrY + (QR_MARGIN + y) * module,
                                          (x - runStart) * module,
                                          module));
                        runStart = -1;
                    }
                }
            }

            p.restore();
        }
    }

    const QString shop = configShopName();
    f.setPixelSize(3);
    f.setBold(true);
    p.setFont(f);
    QTextOption textOpt;
    textOpt.setWrapMode(QTextOption::NoWrap);
    textOpt.setAlignment(Qt::AlignLeft | Qt::AlignVCenter);
    p.drawText(QRectF(margin, topY, textW, 4.5), shop, textOpt);

    textOpt.setWrapMode(QTextOption::WordWrap);
    textOpt.setAlignment(Qt::AlignLeft | Qt::AlignTop);
    p.drawText(QRectF(margin, topY + 5.0, textW, 8.0), name.trimmed(), textOpt);

    // Bottom-left: price + readable barcode (one line higher).
    const QString priceText = QStringLiteral("Գին: %1").arg(price.trimmed());
    p.drawText(QRectF(margin, pageH - 13.5, textW, 4.0),
               priceText,
               Qt::AlignLeft | Qt::AlignVCenter);

    QTextOption codeOpt;
    codeOpt.setWrapMode(QTextOption::WrapAnywhere);
    codeOpt.setAlignment(Qt::AlignLeft | Qt::AlignTop);
    p.drawText(QRectF(margin, pageH - 9.5, textW, 8.0), barcode, codeOpt);

    return printer->printerState() != QPrinter::Error;
}

bool C5StoreBarcode::printOneBarcode2(const QString &code, const QString &price, QString link,
                                      const QString &name, const QString &sizeList, QPrintDialog &pd)
{
    if(link.isEmpty()) {
        link = " ";
    }

    int levelIndex = 1;
    int versionIndex = 0;
    bool bExtent = true;
    int maskIndex = -1;
    CQR_Encode qrEncode;
    bool successfulEncoding = qrEncode.EncodeData(levelIndex, versionIndex, bExtent, maskIndex, link.toUtf8().data());

    if(!successfulEncoding) {
        //fLog.append("Cannot encode qr image");
    }

    int qrImageSize = qrEncode.m_nSymbleSize;
    int encodeImageSize = qrImageSize + (QR_MARGIN * 2);
    QImage encodeImage(encodeImageSize, encodeImageSize, QImage::Format_Mono);
    encodeImage.fill(1);

    for(int i = 0; i < qrImageSize; i++) {
        for(int j = 0; j < qrImageSize; j++) {
            if(qrEncode.m_byModuleData[i][j]) {
                encodeImage.setPixel(i + QR_MARGIN, j + QR_MARGIN, 0);
            }
        }
    }

    QPixmap pix = QPixmap::fromImage(encodeImage);
    pix = pix.scaled(150, 150);
    QPrinter printer(QPrinter::HighResolution);
    printer.setPrinterName(pd.printer()->printerName());
    printer.setPageOrientation(QPageLayout::Landscape);
    QSizeF szf = printer.pageLayout().pageSize().size(QPageSize::Millimeter);
    szf = pd.printer()->pageLayout().pageSize().size(QPageSize::Millimeter);
    printer.setPageSize(QPageSize(szf, QPageSize::Millimeter));
    QPageSize ps = printer.pageLayout().pageSize();
    ps = pd.printer()->pageLayout().pageSize();
    printer.setPageSize(ps);
    QPixmap px(400, 550);
    px.fill(Qt::white);
    QPainter painter(&px);
    QGraphicsScene gs;
    gs.setSceneRect(0, 0, 400.0, 550.0);
    Barcode128 b;
    qreal plen = 3;
    bool r = b.Encode128C(code.toLatin1().data());
    // b.DrawBarcodeGS(gs, 200 - (b.DrawBarcodeGSLength(0, 150, plen) / 2), 280, 150, 150, plen);
    QFont font = painter.font();
    font.setPointSize(font.pointSize() + 8);
    painter.setFont(font);
    painter.drawImage(QRectF(80, 0, 150, 150), encodeImage);
    QSet<QString> sizes;
    QStringList t = sizeList.split(" ");

    for(const QString &s : std::as_const(t)) {
        sizes.insert(s);
    }

    QStringList sizess = sizes.values();
    std::sort(sizess.begin(), sizess.end());
    int shift = 170 - ((sizess.length() * 65) / 2);

    for(int i = 0; i < sizess.length(); i++) {
        painter.fillRect((i * 50) + 15 + shift, 150, 40, 40, code.mid(0, 2) == sizess.at(i) ? Qt::black : Qt::white);

        if(code.mid(0, 2) == sizess.at(i)) {
            painter.setBrush(Qt::black);
            painter.setPen(Qt::white);
            font.setBold(true);
            painter.setFont(font);
        } else {
            font.setBold(false);
            painter.setFont(font);
            painter.setBrush(Qt::white);
            painter.setPen(Qt::black);
        }

        painter.drawText(QPoint((i * 50) + 20 + shift, 180), sizess.at(i));
    }

    font.setBold(false);
    painter.setFont(font);
    painter.setBrush(Qt::white);
    painter.setPen(Qt::black);
    QFontMetrics mf(painter.font());
    QString code2 = QString("%1x%2x%3x%4").arg(code.mid(0, 2), code.mid(2, 3),
                    code.mid(5, 2), code.mid(7, code.length() - 7));
    qDebug() << mf.horizontalAdvance(code2) << mf.horizontalAdvance(price);
    qDebug() << QPointF(140 - (mf.horizontalAdvance(code2)), 380);
    painter.drawText(QPointF(140 - (mf.horizontalAdvance(code2) / 2), 380), code2);
    painter.drawText(QPointF(140 - (mf.horizontalAdvance(price) / 2), 420), price);
    QPainter pp(&printer);
    pp.drawImage(0, 0, px.toImage());
    gs.render(&pp);
    return printer.printerState() != QPrinter::Error;
}

void C5StoreBarcode::setSearchParameters()
{
    int id;
    QString name;

    if(DlgSelectCurrency::getCurrency(mUser, id, name) == false) {
        return;
    }

    C5Database db;
    db[":f_currency"] = id;
    db.exec("select g.f_scancode, gpr.f_price1 "
            "from c_goods_prices gpr "
            "left join c_goods g on g.f_id=gpr.f_goods "
            "where gpr.f_currency=:f_currency");
    QMap<QString, double> prices;

    while(db.nextRow()) {
        prices[db.getString("f_scancode")] = db.getDouble("f_price1");
    }

    for(int i = 0; i < ui->tbl->rowCount(); i++) {
        double price = prices[ui->tbl->getString(i, 1)];
        ui->tbl->setDouble(i, 4, price);
    }

    db[":f_id"] = id;
    db.exec("select * from e_currency where f_id=:f_id");
    db.nextRow();
    fCurrencyName = db.getString("f_symbol");
}

//ELINA VERSION

bool C5StoreBarcode::printOneBarcode(const QString &code, QPrintDialog &pd)
{
    QPrinter printer(QPrinter::HighResolution);
    printer.setPrinterName(pd.printer()->printerName());
    printer.setPageOrientation(pd.printer()->pageLayout().orientation());
    QSizeF szf = printer.pageLayout().pageSize().size(QPageSize::Millimeter);
    szf = pd.printer()->pageLayout().pageSize().size(QPageSize::Millimeter);
    printer.pageLayout().setPageSize(QPageSize(szf, QPageSize::Millimeter));
    QPageSize ps = printer.pageLayout().pageSize();
    ps = pd.printer()->pageLayout().pageSize();
    printer.setPageSize(ps);
    QPainter p(&printer);
    Barcode93 b;
    b.Encode93(code.toLatin1().data());
    QFont f("ArTarumianHandes", 40, QFont::Normal);
    p.setFont(f);
    qreal plen = 2;

    if(code.length() == 4) {
        plen = 2.5;
        f.setPointSize(14);
        f.setBold(true);
        p.setFont(f);
        b.DrawBarcode(p, 150, 60, 180, 180, plen);
        p.drawText(160, 220, code);
        return printer.printerState() != QPrinter::Error;
    }

    p.rotate(90);
    p.translate(0, -420);
    p.drawText(QPoint(40, 50), "elina");
    f.setFamily("Arial");
    f.setPointSize(14);
    p.setFont(f);
    p.drawText(QPoint(20, 110), "MODEL: ");
    f.setBold(true);
    f.setPointSize(16);
    p.setFont(f);
    p.drawText(QPoint(20, 110), "             " + code.right(code.length() - 7));
    f.setBold(false);
    p.setFont(f);

    if(code.left(2).toInt() < 20) {
        f.setPointSize(9);
        p.setFont(f);
        QMap<QString, QString> s;
        s["01"] = "34 36 38";
        s["02"] = "34 36 38 40";
        s["03"] = "34 36 38 40 42";
        s["04"] = "36 36 38 40";
        s["05"] = "36 38 40";
        s["06"] = "36 38 40 42";
        s["07"] = "36 38 40 42 44";
        s["08"] = "38 40 42 44";
        s["09"] = "38 40 42 46";
        s["10"] = "40 42 44 46";
        s["11"] = "42 44 46";
        s["12"] = "46 48 50";
        QStringList sizes = s[code.left(2)].split(" ", Qt::SkipEmptyParts);

        for(int i = 0; i < sizes.count(); i++) {
            p.drawText(QPoint(((i + 1) * 35) - 15, 150), sizes.at(i));
            p.drawText(QPoint(((i + 1) * 35) - 15, 190), "1");
        }

        p.drawText(QPoint(190, 190), QString("pieces: %1").arg(sizes.count()));
    } else {
        f.setBold(false);
        f.setPointSize(14);
        p.setFont(f);
        p.drawText(QPoint(20, 170), "SIZE: ");
        f.setBold(true);
        f.setPointSize(16);
        p.setFont(f);
        p.drawText(QPoint(20, 170), "             " + code.left(2));
    }

    //    Barcode39 b;
    //    b.Encode39(code.toLatin1().data());
    //    Barcode128 b;
    //    b.Encode128A(code.toLatin1().data());
    int of = 0;

    switch(code.length()) {
    case 0:
    case 1:
    case 2:
    case 3:
    case 4:
    case 5:
    case 6:
        of = 80;
        break;

    case 7:
    case 8:
    case 9:
        of = 50;
        break;

    case 10:
        of = 40;
        break;

    default:
        of = 20;
        break;
    }

    b.DrawBarcode(p, of, 210, 270, 270, plen);
    f.setBold(true);
    f.setPointSize(10);
    p.setFont(f);
    QString code2 = QString("%1x%2x%3x%4")
                    .arg(code.left(2))
                    .arg(code.mid(2, 3))
                    .arg(code.mid(5, 2))
                    .arg(code.right(code.length() - 7));
    p.drawText(QPoint(60, 350), code2);
    p.drawText(QPoint(45, 400), "MADE IN ARMENIA");
    return printer.printerState() != QPrinter::Error;
}

void C5StoreBarcode::print()
{
    QPrintDialog pd;

    if(pd.exec() == QDialog::Accepted) {
    } else {
        return;
    }

    for(int i = 0; i < ui->tbl->rowCount(); i++) {
        if(!ui->tbl->checkBox(i, 3)->isChecked()) {
            continue;
        }

        Barcode bc;

        for(int j = 0; j < ui->tbl->lineEdit(i, 2)->getInteger(); j++) {
            QString code = ui->tbl->getString(i, 1);

            if(bc.isEan13(code)) {
                code = code.left(code.length() - 1);
            }

            //VAHE VERSION
            printOneBarcode(code, ui->tbl->getString(i, 4) + " " + fCurrencyName, ui->tbl->getString(i, 6), ui->tbl->getString(i,
                            0), pd);
            //ELINA VERSION
            //printOneBarcode(code, pd);
            ui->tbl->checkBox(i, 3)->setChecked(false);
        }
    }
}

void C5StoreBarcode::print2()
{
    QPrintDialog pd;

    if(pd.exec() == QDialog::Accepted) {
    } else {
        return;
    }

    for(int i = 0; i < ui->tbl->rowCount(); i++) {
        if(!ui->tbl->checkBox(i, 3)->isChecked()) {
            continue;
        }

        Barcode bc;

        for(int j = 0; j < ui->tbl->lineEdit(i, 2)->getInteger(); j++) {
            QString code = ui->tbl->getString(i, 1);

            if(bc.isEan13(code)) {
                code = code.left(code.length() - 1);
            }

            printOneBarcode2(code, ui->tbl->getString(i, 4) + " " + fCurrencyName,
                             ui->tbl->getString(i, 7), ui->tbl->getString(i, 0),
                             ui->tbl->getString(i, 8), pd);
            //printOneBarcode(code, pd);
            ui->tbl->checkBox(i, 3)->setChecked(false);
        }
    }
}

void C5StoreBarcode::printDescriptions()
{
    QPrintDialog pd;

    if(pd.exec() == QDialog::Accepted) {
    } else {
        return;
    }

    for(int i = 0; i < ui->tbl->rowCount(); i++) {
        if(!ui->tbl->checkBox(i, 3)->isChecked()) {
            continue;
        }

        for(int j = 0; j < ui->tbl->lineEdit(i, 2)->getInteger(); j++) {
            QPrinter printer(QPrinter::HighResolution);
            printer.setPrinterName(pd.printer()->printerName());
            printer.setPageOrientation(pd.printer()->pageLayout().orientation());
            QSizeF szf = printer.pageLayout().pageSize().size(QPageSize::Millimeter);
            szf = pd.printer()->pageLayout().pageSize().size(QPageSize::Millimeter);
            szf.setWidth(250);
            //    szf.setHeight(20);
            printer.pageLayout().setPageSize(QPageSize(szf, QPageSize::Millimeter));
            QPageSize ps = printer.pageLayout().pageSize();
            ps = pd.printer()->pageLayout().pageSize();
            printer.setPageSize(ps);
            QPainter p(&printer);
            QFont f("Arial", 6, QFont::Normal);
            p.setFont(f);
            QRectF tr(80, 20, 200, 200);
            QTextOption to;
            to.setWrapMode(QTextOption::WordWrap);
            p.drawText(tr, ui->tbl->getString(i, 5), to);
        }

        ui->tbl->checkBox(i, 3)->setChecked(false);
    }
}

void C5StoreBarcode::setList()
{
    int r1, r2 = ui->tbl->rowCount();

    if(C5StoreBarcodeList::getList(r1, r2)) {
        for(int i = 0; i < ui->tbl->rowCount(); i++) {
            ui->tbl->checkBox(i, 3)->setChecked(false);
        }

        for(int i = r1; i < r2; i++) {
            ui->tbl->checkBox(i, 3)->setChecked(true);
        }
    }
}

void C5StoreBarcode::setQtyToOne()
{
    for(int i = 0; i < ui->tbl->rowCount(); i++) {
        ui->tbl->lineEdit(i, 2)->setInteger(1);
    }
}
