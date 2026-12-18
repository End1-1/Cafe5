cmake_minimum_required(VERSION 3.16)

set(CMAKE_UNITY_BUILD ON)

project(OfficeN LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

# -----------------------
# Qt6 Components
# -----------------------
find_package(Qt6 REQUIRED COMPONENTS
    Core
    Gui
    Widgets
    Network
    PrintSupport
    Sql
    Pdf
    PdfWidgets
    Multimedia
    Concurrent
    Xml
    WebSockets
    LinguistTools
)

qt_standard_project_setup()

# -----------------------
# OpenSSL Configuration
# -----------------------
set(OPENSSL_ROOT_DIR "C:/Development/OpenSSL-Win64")
find_package(OpenSSL REQUIRED)

# -----------------------
# Resources (Qt6)
# -----------------------
qt_add_resources(QT_RESOURCES
    ../resources/res.qrc
    lang.qrc
)

# -----------------------
# All Sources, Headers and UI
# -----------------------
set(APP_SOURCES
    ${QT_RESOURCES}
    main.cpp
    ../Cafe5/c5uilanguage.cpp
    res.rc
    rc.h
    version.h

    # UI Files
    ../NTable/nsearchdlg.ui
    ../NTable/ntreewidget.ui
    rwaiterorder.ui
    ../Reports/cr5consuptionbysalesqty.ui
    ../Classes/calculator.ui
    ../Classes/notificationwidget.ui
    ../Controls/c5tablewithtotal.ui
    ../Controls/combosearchview.ui
    ../Editors/c5cashname.ui
    ../Editors/ce5currency.ui
    ../Editors/ce5currencycrossrate.ui
    ../Editors/ce5currencycrossraterecord.ui
    ../Editors/ce5currencyrate.ui
    ../Editors/ce5dishpackage.ui
    ../Editors/ce5goodsmodel.ui
    ../Editors/ce5mfprocess.ui
    ../Editors/ce5mfprocessstage.ui
    ../Editors/ce5mfproduct.ui
    ../Editors/ce5mftask.ui
    ../Editors/ce5mfworkshop.ui
    ../Editors/ce5ordermark.ui
    ../Editors/ce5packagelist.ui
    ../Editors/ce5storereason.ui
    ../Forms/armsoftexportoptions.ui
    ../Forms/c5saledoc.ui

    ../Forms/c5changedocinputprice.ui
    ../Forms/c5changepassword.ui
    ../Forms/c5changepriceofgroup.ui


    ../Forms/c5datasynchronize.ui
    ../Forms/c5daterange.ui
    ../Forms/c5dbresetoption.ui
    ../Forms/c5dbuseraccess.ui
    ../Forms/c5dishgroupaction.ui
    ../Forms/c5dishselfcostgenprice.ui
    ../Forms/c5dlgselectreporttemplate.ui
    ../Forms/c5filtervalues.ui
    ../Forms/c5goodsimage.ui
    ../Forms/c5goodspricing.ui
    ../Forms/c5goodsspecialprices.ui
    ../Forms/c5grouppermissionseditor.ui
    ../Forms/c5inputdate.ui
    ../Forms/c5login.ui
    ../Forms/c5mainwindow.ui
    ../Forms/c5passwords.ui
    ../Forms/dlguserfingerprint.ui
    ../Forms/c5progressdialog.ui
    ../Forms/c5route.ui



    ../Forms/c5goodsprice.ui
    c5aboutdlg.ui
    ../Forms/c5salefromstoreorder.ui
    ../Forms/c5selector.ui
    ../Forms/c5srofinventory.ui
    ../Forms/c5storebarcode.ui
    ../Forms/c5storebarcodelist.ui
    ../Forms/dlgprintbarcodelabels.ui
    ../Forms/dlgbarcodelabeltemplate.ui

    ../Forms/c5storedocselectprinttemplate.ui
    c5storeinventory.ui
    ../Forms/c5toolbarwidget.ui
    ../Forms/c5translatorform.ui

    ../Forms/change.ui
    ../Forms/cr5routereport.ui

    ../Forms/dlgchangeoutputstore.ui
    ../Forms/dlgconfigtable.ui
    ../Forms/dlgdirtystoredoc.ui
    ../Forms/dlgdriverroutedate.ui
    ../Forms/dlgexportsaletoasoptions.ui
    ../Forms/dlglist2.ui
    ../Forms/dlgnewcl.ui
    ../Forms/dlgqty.ui
    ../Forms/dlgreservgoods.ui
    ../NTable/ntablewidget.ui
    ../Forms/dlgselectcurrency.ui
    ../Forms/dlgsemireadyinout.ui
    ../Forms/dlgsetwaiterordercl.ui

    ../Forms/goodsasmap.ui
    ../Forms/httpquerydialog.ui
    ../Forms/mfprocessproductpriceupdate.ui
    ../Forms/partnersasmap.ui
    ../Forms/touchdlgphonenumber.ui
    ../Forms/touchentertaxreceiptnumber.ui

    ../Reports/c5customfilter.ui
    ../Reports/cr5breezeservice.ui
    ../Reports/cr5carvisitsfilter.ui
    ../Reports/cr5cashdetailedfilter.ui
    ../Reports/cr5cashmovementfilter.ui
    ../Reports/cr5consuptionreasonfilter.ui

    ../Reports/cr5currencycrossratehistoryfilter.ui
    ../Reports/cr5currencyratehistoryfilter.ui
    ../Reports/cr5draftoutputbyrecipefilter.ui
    ../Reports/cr5goodsfilter.ui
    ../Reports/cr5goodsimages.ui
    ../Reports/cr5goodsqtyreminderfilter.ui
    ../Reports/cr5goodsreservationsfilter.ui
    ../Reports/cr5materialinstoreuncomplectfilter.ui
    ../Reports/cr5materialmoveuncomplectfilter.ui
    ../Reports/cr5menureviewfilter.ui
    ../Reports/cr5mfdaily.ui
    ../Reports/cr5mfgeneralreportfilter.ui
    ../Reports/cr5reportsfilter.ui
    ../Reports/cr5routedailyfilter.ui
    ../Reports/cr5salarybyworkersfilter.ui
    ../Reports/cr5saleandstorefilter.ui
    ../Reports/cr5saleflags.ui
    ../Reports/cr5salefromstoretotalfilter.ui
    ../Reports/cr5saleremoveddishesfilter.ui
    ../Reports/cr5salesbydishesfilter.ui
    ../Reports/cr5usersfilter.ui
    ../Cafe5/c5message.ui
    ../Classes/c5grid.ui
    ../Classes/c5gridgilter.ui
    ../Reports/cr5commonsalesfilter.ui
    ../Reports/c5settingswidget.ui
    ../Reports/cr5materialinstorefilter.ui
    ../Reports/cr5goodsmovementfilter.ui
    ../Reports/cr5tstoreextrafilter.ui
    ../Reports/cr5documentsfilter.ui
    ../Reports/cr5consumptionbysalesfilter.ui
    ../Editors/ce5partner.ui
    ../Editors/c5editor.ui
    ../Editors/ce5goodsunit.ui
    ../Editors/ce5storage.ui
    ../Editors/ce5goods.ui
    ../Editors/ce5dishpart1.ui
    ../Editors/ce5dishpart2.ui
    ../Editors/c5dishwidget.ui
    ../Editors/ce5menuname.ui
    ../Editors/ce5goodsgroup.ui
    ../Editors/ce5usergroup.ui
    ../Editors/ce5user.ui
    ../Editors/ce5creditcard.ui
    ../Editors/ce5dishremovereason.ui
    ../Editors/ce5discountcard.ui
    ../Reports/cr5salefromstorefilter.ui
    ../Editors/ce5halls.ui
    ../Editors/ce5table.ui
    ../Editors/ce5createtablesforhall.ui
    ../Reports/cr5menutranslator.ui
    ../Reports/cr5storedocumentsfilter.ui
    ../NTable/nloadingdlg.ui
    ../NTable/nfilterdlg.ui
    ../Forms/c5codenameselector.ui
    ../Forms/c5connectiondialog.ui
    ../Forms/c5fiscalcancel.ui
    ../Forms/c5goodsspecialprice.ui
    ../Forms/c5menu.ui
    ../Forms/dlgimportfromas.ui
    ../StructModel/c5structtableview.ui
    c5discountredeem.ui
    c5storedecompilation.ui
    c5storemovement.ui
    c5storecomplectation.ui
    dlgemarks.ui
    dwaiterworkstationconfig.ui
    rabstracteditordialog.ui
    rabstracteditorreport.ui
    rworkstationsreport.ui
    rgoodsreport.ui
    rmenureport.ui
    rconsumedgoods.ui
    dlggoodscomment.ui
    dlgservicevalue.ui
    dlgmenuname.ui
    dlgconfirmnumber.ui
    dlgaxrestaurant.ui
    dlgfiscalmachine.ui
    dlgcashbox.ui
    dlgpaymenttype.ui
    dlgprinter.ui
    dlgprintalias.ui
    dlgstorage.ui
    dlgapikey.ui
    dlgcashdiscrepancy.ui
    dlginventorysemireadylist.ui
    dlgsalarydishsales.ui
    dlgsolditemorders.ui
    dlgsolditemcogs.ui
    dlgsolditemcorrectcogs.ui
    dlgsolditemrecipe.ui
    c5revenuecashop.ui
    wdashboardsettings.ui

    rworkstationconfigcommon.ui
    rworkstationconfigshop.ui
    rworkstationconfigwaiter.ui
    rqrmenueditor.ui
    dlgqrmenuphoto.ui
    wdashboard.ui
    worderinspector.ui
    wdishkitchentimesdlg.ui
    rfilterdialog.ui
    c5storeinput.ui

    # Headers
    ../Classes/QProgressIndicator.h
    ../Classes/c5servername.h
    ../Classes/c5tableview.h
    ../dictionaries/dict_payment_type.h
    ../dictionaries/dict_goods_types.h
    ../Classes/ean8generator.h
    ../NTable/nhandler.h
    ../NTable/nsearchdlg.h
    ../NTable/ntreemodel.h
    ../NTable/ntreenode.h
    ../NTable/ntreewidget.h
    ../NTable/treemodel.h
    ../classes/c5codenameselectorfunctions.h
    rfilterproxymodel.h
    rwaiterorder.h
    ../NTable/ntablemodel.h
    ../NTable/ndataprovider.h
    ../NTable/nloadingdlg.h
    ../Reports/cr5consuptionbysalesqty.h
    ../Cafe5/c5double.h
    ../Cafe5/c5systempreference.h
    ../Classes/QRCodeGenerator.h
    ../Classes/barcode5.h
    ../Classes/c5document.h
    ../Classes/c5filterwidget.h
    ../Classes/c5printrecipta4.h
    ../Classes/c5random.h
    ../Classes/c5replacecharacter.h
    ../Classes/c5reporttemplatedriver.h
    ../Classes/c5threadobject.h
    ../Classes/c5user.h
    ../Classes/calculator.h
    ../Classes/chatmessage.h
    ../Classes/goodsreserve.h
    ../Classes/notificationwidget.h
    ../Classes/proxytablewidgetdatabase.h
    ../Controls/c5cleartablewidget.h
    ../Controls/c5combotable.h
    ../Controls/c5guicontrols.h
    ../Controls/c5tablewithtotal.h
    ../Controls/combosearchview.h
    ../Editors/c5cashname.h
    ../Editors/ce5currency.h
    ../Editors/ce5currencycrossrate.h
    ../Editors/ce5currencycrossraterecord.h
    ../Editors/ce5currencyrate.h
    ../Editors/ce5dishpackage.h
    ../Editors/ce5goodsbarcodelabelview.h
    ../Editors/ce5goodsmodel.h
    ../Editors/ce5mfprocess.h
    ../Editors/ce5mfprocessstage.h
    ../Editors/ce5mfproduct.h
    ../Editors/ce5mftask.h
    ../Editors/ce5mfworkshop.h
    ../Classes/amkbd.h
    ../Classes/format_date.h
    ../Classes/logwriter.h
    ../Forms/c5goodsprice.h
    ../NTable/ninterface.h
    c5aboutdlg.h
    ../Editors/ce5ordermark.h
    ../Editors/ce5packagelist.h
    ../Editors/ce5storereason.h
    ../Forms/armsoftexportoptions.h
    ../Forms/c5saledoc.h
    ../Forms/barcode.h

    ../Forms/c5changedocinputprice.h
    ../Forms/c5changepassword.h
    ../Forms/c5changepriceofgroup.h


    ../Forms/c5datasynchronize.h
    ../Forms/c5daterange.h
    ../Forms/c5dbresetoption.h
    ../Forms/c5dbuseraccess.h
    ../Forms/c5dishgroupaction.h
    ../Forms/c5dishselfcostgenprice.h
    ../Forms/c5dlgselectreporttemplate.h
    ../Forms/c5filtervalues.h
    ../Forms/c5goodsimage.h
    ../Forms/c5goodspricing.h
    ../Forms/c5goodsspecialprices.h
    ../Forms/c5grouppermissionseditor.h
    ../Forms/c5inputdate.h
    ../Forms/c5login.h
    ../Forms/c5mainwindow.h
    ../Forms/c5passwords.h
    ../Forms/dlguserfingerprint.h
    zkfingerprintreader.h
    ../Forms/c5progressdialog.h
    ../Forms/c5reportwidget.h
    ../Forms/c5route.h



    ../Forms/c5salefromstoreorder.h
    ../Forms/c5selector.h
    ../Forms/c5srofinventory.h
    ../Forms/c5storebarcode.h
    ../Forms/c5storebarcodelist.h
    ../Forms/dlgprintbarcodelabels.h
    ../Forms/dlgbarcodelabeltemplate.h

    ../Forms/c5storedocselectprinttemplate.h
    c5storeinventory.h
    ../Forms/c5tablewidgetwithselector.h
    ../Forms/c5toolbarwidget.h
    ../Forms/c5translatorform.h

    ../Forms/change.h
    ../Forms/cr5routereport.h

    ../Forms/dlgchangeoutputstore.h
    ../Forms/dlgconfigtable.h
    ../Forms/dlgdirtystoredoc.h
    ../Forms/dlgdriverroutedate.h
    ../Forms/dlgexportsaletoasoptions.h
    ../Forms/dlglist2.h
    ../Forms/dlgnewcl.h
    ../Forms/dlgqty.h
    ../Forms/dlgreservgoods.h
    ../Forms/dlgselectcurrency.h
    ../Forms/dlgsemireadyinout.h
    ../Forms/dlgsetwaiterordercl.h

    ../Forms/goodsasmap.h
    ../Forms/httpquerydialog.h
    ../Forms/mfprocessproductpriceupdate.h
    ../Forms/partnersasmap.h
    ../Forms/touchdlgphonenumber.h
    ../Forms/touchentertaxreceiptnumber.h

    ../Reports/c5customfilter.h
    ../Reports/cr5breezeservice.h
    ../Reports/cr5carvisits.h
    ../Reports/cr5carvisitsfilter.h

    ../Reports/cr5cashdetailedfilter.h
    ../Reports/cr5cashmovement.h
    ../Reports/cr5cashmovementfilter.h
    ../Reports/cr5cashnames.h
    ../Reports/cr5complectations.h
    ../Reports/cr5consuptionreason.h
    ../Reports/cr5consuptionreasonfilter.h


    ../Reports/cr5currencies.h
    ../Reports/cr5currencycrossrate.h
    ../Reports/cr5currencycrossratehistory.h
    ../Reports/cr5currencycrossratehistoryfilter.h
    ../Reports/cr5currencyratehistory.h
    ../Reports/cr5currencyratehistoryfilter.h
    ../Reports/cr5custom.h
    ../Reports/cr5dishpackage.h

    ../Reports/cr5draftoutputbyrecipefilter.h
    ../Reports/cr5generalreportonlydate.h
    ../Reports/cr5goodsfilter.h
    ../Reports/cr5goodsimages.h
    ../Reports/cr5goodsqtyreminder.h
    ../Reports/cr5goodsqtyreminderfilter.h
    ../Reports/cr5goodsreservations.h
    ../Reports/cr5goodsreservationsfilter.h
    ../Reports/cr5materialinstoreuncomplect.h
    ../Reports/cr5materialinstoreuncomplectfilter.h
    ../Reports/cr5materialmoveuncomplect.h
    ../Reports/cr5materialmoveuncomplectfilter.h
    ../Reports/cr5menureviewfilter.h
    ../Reports/cr5mfactions.h
    ../Reports/cr5mfactionstage.h
    ../Reports/cr5mfactivetasks.h
    ../Reports/cr5mfdaily.h
    ../Reports/cr5mfgeneralreport.h
    ../Reports/cr5mfgeneralreportfilter.h
    ../Reports/cr5mfproduct.h
    ../Reports/cr5mfworkshops.h
    ../Reports/cr5ordermarks.h
    ../Reports/cr5preorders.h
    ../Reports/cr5printers.h
    ../Reports/cr5reports.h
    ../Reports/cr5reportsfilter.h

    ../Reports/cr5routedailyfilter.h
    ../Reports/cr5salarybyworkers.h
    ../Reports/cr5salarybyworkersfilter.h
    ../Reports/cr5saleandstorefilter.h
    ../Reports/cr5saleflags.h
    ../Reports/cr5salefromstoretotal.h
    ../Reports/cr5salefromstoretotalfilter.h

    ../Reports/cr5saleremoveddishesfilter.h
    ../Reports/cr5salesbydishes.h
    ../Reports/cr5salesbydishesfilter.h
    ../Reports/cr5storereason.h
    ../Reports/cr5usersfilter.h
    ../Service5Working/utils/servicecommands.h
    ../Cafe5/c5config.h
    ../Cafe5/c5database.h
    ../Cafe5/c5dialog.h
    ../Cafe5/c5message.h
    ../Cafe5/c5utils.h
    ../Cafe5/c5cashoperationtypes.h
    ../Classes/c5permissions.h
    ../Classes/c5grid.h
    ../Reports/cr5usersgroups.h
    ../Reports/cr5users.h
    ../Classes/c5tablemodel.h
    ../Classes/c5textdelegate.h
    ../Classes/c5combodelegate.h
    ../Classes/c5cache.h
    ../Controls/c5lineedit.h
    ../Controls/c5combobox.h

    ../Classes/c5gridgilter.h
    ../Reports/cr5commonsalesfilter.h
    ../Controls/c5dateedit.h
    ../Classes/c5widget.h
    ../Controls/c5checkbox.h
    ../Reports/cr5databases.h
    ../Reports/cr5dishpart1.h
    ../Reports/cr5dishpart2.h
    ../Reports/cr5settings.h
    ../Reports/c5settingswidget.h
    ../Reports/cr5goodsunit.h
    ../Reports/cr5goodsgroup.h
    ../Reports/cr5goods.h
    ../Controls/c5lineeditwithselector.h
    ../Reports/cr5goodsstorages.h
    ../Reports/cr5goodspartners.h
    ../Controls/c5tablewidget.h

    ../Reports/cr5materialsinstore.h
    ../Reports/cr5materialinstorefilter.h

    ../Reports/cr5goodsmovementfilter.h
    ../Controls/c5graphicsview.h

    ../Reports/cr5tstoreextrafilter.h
    ../Reports/cr5menunames.h
    ../Classes/c5datedelegate.h
    ../Reports/cr5documentsfilter.h

    ../Reports/cr5consumptionbysalesfilter.h
    ../Editors/ce5partner.h
    ../Editors/c5editor.h
    ../Editors/ce5editor.h
    ../Editors/ce5goodsunit.h
    ../Editors/ce5storage.h
    ../Editors/ce5goods.h
    ../Editors/ce5dishpart1.h
    ../Editors/ce5dishpart2.h
    ../Editors/c5dishwidget.h
    ../Editors/ce5menuname.h
    ../Editors/ce5goodsgroup.h
    ../Editors/ce5usergroup.h
    ../Editors/ce5user.h
    ../Reports/cr5creditcards.h
    ../Editors/ce5creditcard.h
    ../Reports/cr5dishremovereason.h
    ../Editors/ce5dishremovereason.h
    ../Reports/cr5discountsystem.h
    ../Editors/ce5discountcard.h

    ../Reports/cr5salefromstorefilter.h
    ../Reports/cr5hall.h
    ../Editors/ce5halls.h
    ../Reports/cr5tables.h
    ../Editors/ce5table.h
    ../Editors/ce5createtablesforhall.h
    ../Reports/cr5menutranslator.h

    ../Reports/cr5storedocumentsfilter.h
    ../Classes/fileversion.h

    ../NTable/nfilterdlg.h
    ../Classes/appwebsocket.h
    ../Classes/c5htmlprint.h
    ../dictionaries/dict_dish_state.h
    ../Forms/c5codenameselector.h
    ../Forms/c5connectiondialog.h
    ../Forms/c5fiscalcancel.h
    ../Forms/c5goodsspecialprice.h
    ../Forms/c5menu.h
    ../Forms/dlgimportfromas.h
    ../Service5/worker/c5jsonparser.h
    ../Service5/worker/c5structtraits.h
    ../Service5/worker/socketstruct.h
    ../Service5/worker/struct_dish.h
    ../Service5/worker/struct_goods_group.h
    ../Service5/worker/struct_goods_item.h
    ../Service5/worker/struct_hall.h
    ../Service5/worker/struct_parent.h
    ../Service5/worker/struct_partner.h
    ../Service5/worker/struct_storage_item.h
    ../Service5/worker/struct_table.h
    ../Service5/worker/struct_waiter_dish.h
    ../Service5/worker/struct_waiter_order.h
    ../Service5/worker/struct_workstationitem.h
    ../StructModel/c5structmodel.h
    ../StructModel/c5structtableview.h
    c5discountredeem.h
    c5officedialog.h
    ../Cafe5/c5uilanguage.h
    c5officewidget.h
    c5storedecompilation.h
    c5storemovement.h
    c5storecomplectation.h
    dlgemarks.h
    dwaiterworkstationconfig.h
    rabstracteditordialog.h
    rabstracteditorreport.h
    c5revenuecashop.h
    c5cashtransfer.h
    wdashboardsettings.h
    rabstractspecialwidget.h
    ../dictionaries/dict_workstation.h

    rworkstationconfigwidget.h
    rworkstationconfigcommon.h
    rworkstationconfigshop.h
    rworkstationconfigwaiter.h
    wdashboard.h
    worderinspector.h
    wdishkitchentimesdlg.h
    ../dictionaries/dict_doc_reason.h
    rfilterdialog.h
    ../../desktop.newtax/Src/printtaxn.h
    ../Forms/previewdialog.h
    c5storeinput.h
    store_barcode.h

    # Sources
    ../Classes/QProgressIndicator.cpp
    ../Classes/c5servername.cpp
    ../Classes/c5tableview.cpp
    ../dictionaries/dict_payment_type.cpp
    ../dictionaries/dict_goods_types.cpp
    ../Classes/ean8generator.cpp
    ../NTable/nhandler.cpp
    ../NTable/nsearchdlg.cpp
    ../NTable/ntreemodel.cpp
    ../NTable/ntreenode.cpp
    ../NTable/ntreewidget.cpp
    ../NTable/treemodel.cpp
    ../dictionaries/dict_dish_state.cpp
    rfilterproxymodel.cpp
    rwaiterorder.cpp
    ../NTable/ntablemodel.cpp
    ../NTable/ndataprovider.cpp
    ../NTable/ntablewidget.cpp
    ../NTable/nloadingdlg.cpp
    ../Reports/cr5consuptionbysalesqty.cpp
    ../Cafe5/c5double.cpp
    ../Cafe5/c5systempreference.cpp
    ../Classes/QRCodeGenerator.cpp
    ../Classes/c5document.cpp
    ../Classes/c5filterwidget.cpp
    ../Classes/c5printrecipta4.cpp
    ../Classes/c5random.cpp
    ../Classes/c5replacecharacter.cpp
    ../Classes/c5reporttemplatedriver.cpp
    ../Classes/c5threadobject.cpp
    ../Classes/c5user.cpp
    ../Classes/calculator.cpp
    ../Classes/notificationwidget.cpp
    ../Classes/proxytablewidgetdatabase.cpp
    ../Controls/c5cleartablewidget.cpp
    ../Controls/c5combotable.cpp
    ../Controls/c5guicontrols.cpp
    ../Controls/c5tablewithtotal.cpp
    ../Controls/combosearchview.cpp
    ../Editors/c5cashname.cpp
    ../Editors/ce5currency.cpp
    ../Editors/ce5currencycrossrate.cpp
    ../Editors/ce5currencycrossraterecord.cpp
    ../Editors/ce5currencyrate.cpp
    ../Editors/ce5dishpackage.cpp
    ../Editors/ce5goodsbarcodelabelview.cpp
    ../Editors/ce5goodsmodel.cpp
    ../Editors/ce5mfprocess.cpp
    ../Editors/ce5mfprocessstage.cpp
    ../Editors/ce5mfproduct.cpp
    ../Editors/ce5mftask.cpp
    ../Editors/ce5mfworkshop.cpp
    ../Editors/ce5ordermark.cpp
    ../Editors/ce5packagelist.cpp
    ../Editors/ce5storereason.cpp
    ../Forms/armsoftexportoptions.cpp
    ../Forms/c5saledoc.cpp
    ../Forms/barcode.cpp

    ../Forms/c5changedocinputprice.cpp
    ../Forms/c5changepassword.cpp
    ../Forms/c5changepriceofgroup.cpp


    ../Forms/c5datasynchronize.cpp
    ../Forms/c5daterange.cpp
    ../Forms/c5dbresetoption.cpp
    ../Forms/c5dbuseraccess.cpp
    ../Forms/c5dishgroupaction.cpp
    ../Forms/c5dishselfcostgenprice.cpp
    ../Forms/c5dlgselectreporttemplate.cpp
    ../Forms/c5filtervalues.cpp
    ../Forms/c5goodsimage.cpp
    ../Forms/c5goodspricing.cpp
    ../Forms/c5goodsspecialprices.cpp
    ../Forms/c5grouppermissionseditor.cpp
    ../Forms/c5inputdate.cpp
    ../Forms/c5login.cpp
    ../Forms/c5mainwindow.cpp
    ../Forms/c5passwords.cpp
    ../Forms/dlguserfingerprint.cpp
    zkfingerprintreader.cpp
    ../Forms/c5progressdialog.cpp
    ../Forms/c5reportwidget.cpp
    ../Forms/c5route.cpp



    ../Forms/c5salefromstoreorder.cpp
    ../Forms/c5selector.cpp
    ../Forms/c5srofinventory.cpp
    ../Forms/c5storebarcode.cpp
    ../Forms/c5storebarcodelist.cpp
    ../Forms/dlgprintbarcodelabels.cpp
    ../Forms/dlgbarcodelabeltemplate.cpp

    ../Forms/c5storedocselectprinttemplate.cpp
    c5storeinventory.cpp
    ../Forms/c5tablewidgetwithselector.cpp
    ../Forms/c5toolbarwidget.cpp
    ../Forms/c5translatorform.cpp

    ../Forms/change.cpp
    ../Forms/cr5routereport.cpp

    ../Forms/dlgchangeoutputstore.cpp
    ../Forms/dlgconfigtable.cpp
    ../Forms/dlgdirtystoredoc.cpp
    ../Forms/dlgdriverroutedate.cpp
    ../Forms/dlgexportsaletoasoptions.cpp
    ../Forms/dlglist2.cpp
    ../Forms/dlgnewcl.cpp
    ../Forms/dlgqty.cpp
    ../Forms/dlgreservgoods.cpp
    ../Forms/dlgselectcurrency.cpp
    ../Forms/dlgsemireadyinout.cpp
    ../Forms/dlgsetwaiterordercl.cpp

    ../Forms/goodsasmap.cpp
    ../Forms/httpquerydialog.cpp
    ../Forms/mfprocessproductpriceupdate.cpp
    ../Forms/partnersasmap.cpp
    ../Forms/touchdlgphonenumber.cpp
    ../Forms/touchentertaxreceiptnumber.cpp

    ../Reports/c5customfilter.cpp
    ../Reports/cr5breezeservice.cpp
    ../Reports/cr5carvisits.cpp
    ../Reports/cr5carvisitsfilter.cpp

    ../Reports/cr5cashdetailedfilter.cpp
    ../Reports/cr5cashmovement.cpp
    ../Reports/cr5cashmovementfilter.cpp
    ../Reports/cr5cashnames.cpp
    ../Reports/cr5complectations.cpp
    ../Reports/cr5consuptionreason.cpp
    ../Reports/cr5consuptionreasonfilter.cpp


    ../Reports/cr5currencies.cpp
    ../Reports/cr5currencycrossrate.cpp
    ../Reports/cr5currencycrossratehistory.cpp
    ../Reports/cr5currencycrossratehistoryfilter.cpp
    ../Reports/cr5currencyratehistory.cpp
    ../Reports/cr5currencyratehistoryfilter.cpp
    ../Reports/cr5custom.cpp
    ../Classes/amkbd.cpp
    ../Classes/logwriter.cpp
    ../Forms/c5goodsprice.cpp
    ../NTable/ninterface.cpp
    c5aboutdlg.cpp
    ../Reports/cr5dishpackage.cpp

    ../Reports/cr5draftoutputbyrecipefilter.cpp
    ../Reports/cr5generalreportonlydate.cpp
    ../Reports/cr5goodsfilter.cpp
    ../Reports/cr5goodsimages.cpp
    ../Reports/cr5goodsqtyreminder.cpp
    ../Reports/cr5goodsqtyreminderfilter.cpp
    ../Reports/cr5goodsreservations.cpp
    ../Reports/cr5goodsreservationsfilter.cpp
    ../Reports/cr5materialinstoreuncomplect.cpp
    ../Reports/cr5materialinstoreuncomplectfilter.cpp
    ../Reports/cr5materialmoveuncomplect.cpp
    ../Reports/cr5materialmoveuncomplectfilter.cpp
    ../Reports/cr5menureviewfilter.cpp
    ../Reports/cr5mfactions.cpp
    ../Reports/cr5mfactionstage.cpp
    ../Reports/cr5mfactivetasks.cpp
    ../Reports/cr5mfdaily.cpp
    ../Reports/cr5mfgeneralreport.cpp
    ../Reports/cr5mfgeneralreportfilter.cpp
    ../Reports/cr5mfproduct.cpp
    ../Reports/cr5mfworkshops.cpp
    ../Reports/cr5ordermarks.cpp
    ../Reports/cr5preorders.cpp
    ../Reports/cr5printers.cpp
    ../Reports/cr5reports.cpp
    ../Reports/cr5reportsfilter.cpp

    ../Reports/cr5routedailyfilter.cpp
    ../Reports/cr5salarybyworkers.cpp
    ../Reports/cr5salarybyworkersfilter.cpp
    ../Reports/cr5saleandstorefilter.cpp
    ../Reports/cr5saleflags.cpp
    ../Reports/cr5salefromstoretotal.cpp
    ../Reports/cr5salefromstoretotalfilter.cpp

    ../Reports/cr5saleremoveddishesfilter.cpp
    ../Reports/cr5salesbydishes.cpp
    ../Reports/cr5salesbydishesfilter.cpp
    ../Reports/cr5storereason.cpp
    ../Reports/cr5usersfilter.cpp
    ../Cafe5/c5config.cpp
    ../Cafe5/c5registrysettings.cpp
    ../Cafe5/c5database.cpp
    ../Cafe5/c5dialog.cpp
    ../Cafe5/c5message.cpp
    ../Cafe5/c5utils.cpp
    ../Classes/c5permissions.cpp
    ../Classes/c5grid.cpp
    ../Reports/cr5usersgroups.cpp
    ../Reports/cr5users.cpp
    ../Classes/c5tablemodel.cpp
    ../Classes/c5textdelegate.cpp
    ../Classes/c5combodelegate.cpp
    ../Classes/c5cache.cpp
    ../Controls/c5lineedit.cpp
    ../Controls/c5combobox.cpp

    ../Classes/c5gridgilter.cpp
    ../Reports/cr5commonsalesfilter.cpp
    ../Controls/c5dateedit.cpp
    ../Classes/c5widget.cpp
    ../Controls/c5checkbox.cpp
    ../Reports/cr5databases.cpp
    ../Reports/cr5dishpart1.cpp
    ../Reports/cr5dishpart2.cpp
    ../Reports/cr5settings.cpp
    ../Reports/c5settingswidget.cpp
    ../Reports/cr5goodsunit.cpp
    ../Reports/cr5goodsgroup.cpp
    ../Reports/cr5goods.cpp
    ../Reports/dlggoodsassignprop.h
    ../Reports/dlggoodsassignprop.cpp
    ../Reports/dlggoodsassignprop.ui
    ../Reports/dlggoodsproplog.h
    ../Reports/dlggoodsproplog.cpp
    ../Reports/dlggoodsproplog.ui
    ../Controls/c5lineeditwithselector.cpp
    ../Reports/cr5goodsstorages.cpp
    ../Reports/cr5goodspartners.cpp
    ../Controls/c5tablewidget.cpp

    ../Reports/cr5materialsinstore.cpp
    ../Reports/cr5materialinstorefilter.cpp

    ../Reports/cr5goodsmovementfilter.cpp
    ../Controls/c5graphicsview.cpp

    ../Reports/cr5tstoreextrafilter.cpp
    ../Reports/cr5menunames.cpp
    ../Classes/c5datedelegate.cpp
    ../Reports/cr5documentsfilter.cpp

    ../Reports/cr5consumptionbysalesfilter.cpp
    ../Editors/ce5partner.cpp
    ../Editors/c5editor.cpp
    ../Editors/ce5editor.cpp
    ../Editors/ce5goodsunit.cpp
    ../Editors/ce5storage.cpp
    ../Editors/ce5goods.cpp
    ../Editors/ce5dishpart1.cpp
    ../Editors/ce5dishpart2.cpp
    ../Editors/c5dishwidget.cpp
    ../Editors/ce5menuname.cpp
    ../Editors/ce5goodsgroup.cpp
    ../Editors/ce5usergroup.cpp
    ../Editors/ce5user.cpp
    ../Reports/cr5creditcards.cpp
    ../Editors/ce5creditcard.cpp
    ../Reports/cr5dishremovereason.cpp
    ../Editors/ce5dishremovereason.cpp
    ../Reports/cr5discountsystem.cpp
    ../Editors/ce5discountcard.cpp

    ../Reports/cr5salefromstorefilter.cpp
    ../Reports/cr5hall.cpp
    ../Editors/ce5halls.cpp
    ../Reports/cr5tables.cpp
    ../Editors/ce5table.cpp
    ../Editors/ce5createtablesforhall.cpp
    ../Reports/cr5menutranslator.cpp

    ../Reports/cr5storedocumentsfilter.cpp
    ../Classes/fileversion.cpp

    ../NTable/nfilterdlg.cpp
    ../Classes/appwebsocket.cpp
    ../Classes/c5htmlprint.cpp
    ../Forms/c5codenameselector.cpp
    ../Forms/c5connectiondialog.cpp
    ../Forms/c5fiscalcancel.cpp
    ../Forms/c5goodsspecialprice.cpp
    ../Forms/c5menu.cpp
    ../Forms/dlgimportfromas.cpp
    ../Service5/worker/socketstruct.cpp
    ../Service5/worker/struct_workstationitem.cpp
    ../StructModel/c5structtableview.cpp
    c5discountredeem.cpp
    c5officedialog.cpp
    c5officewidget.cpp
    c5storedecompilation.cpp
    c5storemovement.cpp
    c5storecomplectation.cpp
    dlgemarks.cpp
    dwaiterworkstationconfig.cpp
    rabstracteditordialog.cpp
    rabstracteditorreport.cpp
    rorderinprogress.cpp
    c5revenuecashop.cpp
    c5cashtransfer.cpp
    wdashboardsettings.cpp
    rabstractspecialwidget.cpp

    rworkstationconfigwidget.cpp
    rworkstationconfigcommon.cpp
    rworkstationconfigshop.cpp
    rworkstationconfigwaiter.cpp
    wdashboard.cpp
    worderinspector.cpp
    wdishkitchentimesdlg.cpp
    rfilterdialog.cpp
    ../../desktop.newtax/Src/printtaxn.cpp
    ../Forms/previewdialog.cpp
    c5storeinput.cpp

    c5salaryeditor.ui
    c5salaryeditor.h
    c5salaryeditor.cpp
    c5salarypaymenteditor.ui
    c5salarypaymenteditor.h
    c5salarypaymenteditor.cpp
)



# -----------------------
# Executable Creation
# -----------------------
add_executable(OfficeN ${APP_SOURCES}
    ../Service5/worker/struct_fiscal_machine.cpp ../Service5/worker/struct_fiscal_machine.h
    ../Service5/worker/struct_doc_store_input.h
    ../Service5/worker/store_doc_status.h ../Service5/worker/store_doc_type.h
    c5storeoutput.cpp c5storeoutput.h c5storeoutput.ui
    office_structs.h
    ../Service5/worker/store_inventory_document.h
    mainwindow.h
    mainwindow.cpp
    ../Service5/worker/struct_currency.h
    ../Service5/worker/struct_cashbox.h
    ../Service5/worker/struct_payment_type.h
    rcashmovement.h rcashmovement.cpp
    rconsumedgoods.h rconsumedgoods.cpp
    rconsumedgoodstree.h rconsumedgoodstree.cpp
    rconsumedgoodstable.h rconsumedgoodstable.cpp
    rsolditemsreport.h rsolditemsreport.cpp
    dlgsolditemorders.h dlgsolditemorders.cpp
    dlgsolditemcogs.h dlgsolditemcogs.cpp
    dlgsolditemcorrectcogs.h dlgsolditemcorrectcogs.cpp
    dlgsolditemrecipe.h dlgsolditemrecipe.cpp
    rstockreport.h rstockreport.cpp
    rstoredocumentsreport.h rstoredocumentsreport.cpp
    rstoremovesreport.h rstoremovesreport.cpp
    rdebts.h rdebts.cpp
    rsalary.h rsalary.cpp
    dlgsalarypay.h dlgsalarypay.cpp dlgsalarypay.ui
    dlgdebtsredeem.h dlgdebtsredeem.cpp dlgdebtsredeem.ui
    dlgdebtopening.h dlgdebtopening.cpp dlgdebtopening.ui
    storeinputxmlimport.h storeinputxmlimport.cpp
    dlgstoreinputxmlinvoicepick.h dlgstoreinputxmlinvoicepick.cpp dlgstoreinputxmlinvoicepick.ui
    dlgstoreinputxmlinvoicepreview.h dlgstoreinputxmlinvoicepreview.cpp dlgstoreinputxmlinvoicepreview.ui
    dlgstoreinputxmlimportoptions.h dlgstoreinputxmlimportoptions.cpp dlgstoreinputxmlimportoptions.ui
    dlgstoreinputxmlpartnerupdate.h dlgstoreinputxmlpartnerupdate.cpp dlgstoreinputxmlpartnerupdate.ui
    dlgstoreinputxmlgoodsmatch.h dlgstoreinputxmlgoodsmatch.cpp dlgstoreinputxmlgoodsmatch.ui
    dlgstoreinputpayment.h dlgstoreinputpayment.cpp dlgstoreinputpayment.ui
    dlgstoreinputpricewarn.h dlgstoreinputpricewarn.cpp dlgstoreinputpricewarn.ui
    rorderinprogress.h rorderinprogress.cpp
    rtotalreviewreport.h rtotalreviewreport.cpp
    rmenureviewreport.h rmenureviewreport.cpp
    rmenureport.h rmenureport.cpp
    rmenunamesreport.h rmenunamesreport.cpp
    dlgmenuname.h dlgmenuname.cpp
    dlgconfirmnumber.h dlgconfirmnumber.cpp
    rqrmenueditor.h rqrmenueditor.cpp
    dlgqrmenuphoto.h dlgqrmenuphoto.cpp
    dlginventoryblankchooser.h dlginventoryblankchooser.cpp dlginventoryblankchooser.ui
    dlginventoryblankeditor.h dlginventoryblankeditor.cpp dlginventoryblankeditor.ui
    dlginventoryblankdiff.h dlginventoryblankdiff.cpp dlginventoryblankdiff.ui
    dlginventoryblankstorepick.h dlginventoryblankstorepick.cpp dlginventoryblankstorepick.ui
    rworkstationsreport.h rworkstationsreport.cpp
    rgoodsreport.h rgoodsreport.cpp
    rgoodscommentsreport.h rgoodscommentsreport.cpp
    dlggoodscomment.h dlggoodscomment.cpp
    dlgservicevalue.h dlgservicevalue.cpp
    dlgaxrestaurant.h dlgaxrestaurant.cpp
    dlgsalarydishsales.h dlgsalarydishsales.cpp
    rservicevaluesreport.h rservicevaluesreport.cpp
    raxrestaurantsreport.h raxrestaurantsreport.cpp
    rfiscalmachinesreport.h rfiscalmachinesreport.cpp
    dlgfiscalmachine.h dlgfiscalmachine.cpp
    rcashboxesreport.h rcashboxesreport.cpp
    dlgcashbox.h dlgcashbox.cpp
    rpaymenttypesreport.h rpaymenttypesreport.cpp
    rapikeysreport.h rapikeysreport.cpp
    dlgapikey.h dlgapikey.cpp
    dlgpaymenttype.h dlgpaymenttype.cpp
    rprintersreport.h rprintersreport.cpp
    dlgprinter.h dlgprinter.cpp
    rprintaliasesreport.h rprintaliasesreport.cpp
    dlgprintalias.h dlgprintalias.cpp
    rstoragesreport.h rstoragesreport.cpp
    dlgstorage.h dlgstorage.cpp
    dlgcashdiscrepancy.h dlgcashdiscrepancy.cpp
    paymenttypenames.h paymenttypenames.cpp
    dlginventorysemireadylist.h dlginventorysemireadylist.cpp)

set_target_properties(OfficeN PROPERTIES
    UNITY_BUILD ON
    # Это заставит CMake не склеивать файлы, в которых есть UI
    UNITY_BUILD_BATCH_SIZE 16
)

# Если конкретные файлы все равно бесят ошибками, исключаем их:
set_source_files_properties(
    ../Classes/QRCodeGenerator.cpp
    PROPERTIES SKIP_UNITY_BUILD_INCLUSION ON
)

# -----------------------
# Translations (Linguist)
# -----------------------
# Создает таргет OfficeN_lupdate для обновления .ts файлов
qt_add_lupdate(OfficeN
    TS_FILES "FrontDesk.ts"
)

# -----------------------
# Include Directories
# -----------------------
target_include_directories(OfficeN PRIVATE
    ./
    ../Editors
    ../Forms
    ../Controls
    ../Cafe5
    ../Data
    ../Classes
    ../NTable
    ../dictionaries
    ../Reports
    ../TableRecord
    ../Service5/worker
    ../StructModel
    ../../desktop.newtax/src
    ${OPENSSL_INCLUDE_DIR}
)

# -----------------------
# Target Definitions
# -----------------------
target_compile_definitions(OfficeN PRIVATE
    QT_DEPRECATED_WARNINGS
    _DBDRIVER_="QMARIADB"
    _ORGANIZATION_="Jazzve"
    _APPLICATION_="Cafe5"
    _MODULE_="FRONTDESK"
    FRONTDESK
    NETWORKDB
)

# -----------------------
# ZKTeco fingerprint SDK (ztk)
# -----------------------
add_subdirectory(../ztk ${CMAKE_BINARY_DIR}/ztk)

# -----------------------
# Link Libraries
# -----------------------
# Указываем директории для линковки OpenSSL
target_link_directories(OfficeN PRIVATE
    C:/Development/OpenSSL-Win64/lib/VC/x64/MD
)

target_link_libraries(OfficeN PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Widgets
    Qt6::Network
    Qt6::PrintSupport
    Qt6::Sql
    Qt6::Multimedia
    Qt6::Concurrent
    Qt6::Xml
    Qt6::WebSockets
    Qt6::Pdf
    Qt6::PdfWidgets
    OpenSSL::SSL
    OpenSSL::Crypto
    Version.lib
    Ws2_32.lib
    Gdi32.lib
    User32.lib
)

if(TARGET ZKFingerprint)
    target_link_libraries(OfficeN PRIVATE ZKFingerprint)

    foreach(_zkfp_runtime_dll IN LISTS ZKFP_RUNTIME_DLLS)
        get_filename_component(_zkfp_runtime_name "${_zkfp_runtime_dll}" NAME)
        add_custom_command(TARGET OfficeN POST_BUILD
            COMMAND ${CMAKE_COMMAND} -E copy_if_different
                    "${_zkfp_runtime_dll}"
                    "$<TARGET_FILE_DIR:OfficeN>"
            COMMENT "Copy ${_zkfp_runtime_name} next to OfficeN"
        )
    endforeach()

    if(ZKFP_SENSORS_DIR)
        add_custom_command(TARGET OfficeN POST_BUILD
            COMMAND ${CMAKE_COMMAND} -E make_directory
                    "$<TARGET_FILE_DIR:OfficeN>/ZKFPSensors"
            COMMAND ${CMAKE_COMMAND} -E copy_directory
                    "${ZKFP_SENSORS_DIR}"
                    "$<TARGET_FILE_DIR:OfficeN>/ZKFPSensors"
            COMMENT "Copy ZKFPSensors next to OfficeN"
        )
    endif()
endif()

# -----------------------
# QXlsx Integration
# -----------------------
set(CPACK_GENERATOR "" CACHE STRING "Disable CPack in QXlsx" FORCE)
set(CPACK_RESOURCE_FILE_README "" CACHE STRING "" FORCE)

add_subdirectory(C:/Development/projects/qxlsx qxlsx_build)
target_link_libraries(OfficeN PRIVATE QXlsx)

# -----------------------
# MSVC Specific Options
# -----------------------
if (MSVC)
    target_compile_options(OfficeN PRIVATE
        /Zc:strictStrings-
    )
endif()

# -----------------------
# Version Increment (Pre-build)
# -----------------------
if (WIN32)
    add_custom_target(version_inc
        COMMAND powershell -NoProfile -ExecutionPolicy Bypass
                -File ${CMAKE_CURRENT_SOURCE_DIR}/increase_version.ps1
        WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
    )
    add_dependencies(OfficeN version_inc)

    # Make it a GUI application (no console window)
    set_target_properties(OfficeN PROPERTIES
        WIN32_EXECUTABLE TRUE
    )
endif()

add_custom_command(TARGET OfficeN POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E make_directory
            "$<TARGET_FILE_DIR:OfficeN>/templates"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "${CMAKE_CURRENT_SOURCE_DIR}/templates/inventory_blank_a4.html"
            "$<TARGET_FILE_DIR:OfficeN>/templates/inventory_blank_a4.html"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "${CMAKE_CURRENT_SOURCE_DIR}/templates/sale_doc_a4.html"
            "$<TARGET_FILE_DIR:OfficeN>/templates/sale_doc_a4.html"
    COMMENT "Copy print templates"
)
