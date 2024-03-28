/**
 * @File Name          : BS_ClonaOpportunity.cls
 * @Description        :
 * @Author             : eclemente
 * @Group              :
 * @Last Modified By   : eclemente
 * @Last Modified On   : 2019-5-15 17:51:20
 * @Modification Log   :
 *==============================================================================
 * Ver         Date                     Author                    Modification
 *==============================================================================
 * 1.0    2019-5-15 12:50:51   eclemente     Initial Version
**/
public without sharing class BS_ClonaOpportunity {

    @AuraEnabled
    public static Map<Z_Offerta__c, List<ContentDocumentLink>> retrievePreventiviAndFiles(String recordId) {
        Map<Z_Offerta__c, List<ContentDocumentLink>> prevDocsMap = new Map<Z_Offerta__c, List<ContentDocumentLink>>();
        //BICSWT-954, aggiunto sistema origine
        List<Z_Offerta__c> preventiviList = [SELECT Name, Z_Tipo__c, Z_Normativa__c, Z_Stato__c, Z_TotNettoIQ__c, Moltiplicatore__c/*BICSWITCHON*/,Sistema_Origine__c,Sincronizzato__c,NegoziatoAdArticoli__c, (SELECT ContentDocumentId, ContentDocument.Title, ContentDocument.Owner.Name, ContentDocument.FileExtension, ContentDocument.CreatedDate, LinkedEntity.Name, ShareType FROM ContentDocumentLinks) FROM Z_Offerta__c WHERE Opportunity__c = :recordId];
        for (Z_Offerta__c prev : preventiviList) {
            List<ContentDocumentLink> docList = prev.ContentDocumentLinks;
            prevDocsMap.put(prev, docList);
        }
        return prevDocsMap;
    }

    @AuraEnabled
    public static List<ContentDocumentLink> getOptyFiles(String recordId) {
        List<ContentDocumentLink> docList = new List<ContentDocumentLink>();
        List<Opportunity> optyList = new List<Opportunity>();
        try {
            optyList = [SELECT id, Name, (SELECT ContentDocumentId, ContentDocument.Title, ContentDocument.Owner.Name, ContentDocument.FileExtension, ContentDocument.CreatedDate, LinkedEntity.Name, ShareType FROM ContentDocumentLinks) FROM Opportunity where Id = :recordId];
            for (ContentDocumentLink cdl : optyList[0].ContentDocumentLinks) {
                docList.add(cdl);
            }
        } catch (Exception e) {
            throw new aurahandledException(e.getmessage());
        }
        return docList;
    }


    @AuraEnabled
    public static void setIdtoclone(String oldId, String newId) {
        List<Opportunity> oppList = [SELECT Id, Opportunita_Originale__c, RecordTypeDevName__c FROM Opportunity WHERE Id = :newId];
        oppList[0].Opportunita_Originale__c = oldId;
        oppList[0].Venduto__c = null;
        oppList[0].OwnerId = UserInfo.getUserId();//BICSWITCHON POC4 Segnalazione 152
        update oppList;

        if( oppList[0].RecordTypeDevName__c.contains('Cliente')){
            createOli(null,oppList[0].Id,oldId);
        }

    }

    @AuraEnabled
    public static Boolean clonaTotalOpty(String recordId, List<ContentDocumentLink> docList, List<Z_Offerta__c> preventiviList, List<ContentDocumentLink> docPrevsList, String oldId) {

        List<String> prevSincronizzati= new List<String>();

        List<Opportunity> oppList = [SELECT Id, Opportunita_Originale__c, RecordTypeDevName__c FROM Opportunity WHERE Id = :recordId];
        oppList[0].Opportunita_Originale__c = oldId;
        oppList[0].Venduto__c = null;
        oppList[0].OwnerId = UserInfo.getUserId();//BICSWITCHON POC4 Segnalazione 152
        update oppList;

        //setIdtoclone(oldId, recordId);

        String altreTipologieRT = [SELECT Id FROM RecordType WHERE SobjectType = 'Z_Offerta__c' AND Name = 'Altre Tipologie Aperto'].Id;

        System.Debug('BS_ClonaOpportunity - clonaDocsOpty : ' + recordId + ' docList ' + docList + ' docPrevsList ' + docPrevsList);
        Boolean returnValue = false;
        for (ContentDocumentLink cdl : docList) {
            cdl.Id = null;
            cdl.LinkedEntityId = recordId;
            //cdl.ShareType ='I';
        }

        system.debug('lista preventivi  ' + preventiviList);
        for (Z_Offerta__c prev : preventiviList) {
            prevSincronizzati.add(prev.Id);
            prev.CloneFromPreventivoOpty__c = prev.Id;
            //prev.Name = '__replaceNameInTrigger__';
            prev.Sistema_Origine__c = 'Clonato da: ' + prev.Sistema_Origine__c; //BICSWT-954, aggiunto sistema origine
            prev.Id = null;
            prev.Opportunity__c = recordId;
            if (prev.Z_Stato__c != 'In Lavorazione') {
                prev.Z_Stato__c = 'Elaborata';
            }
            prev.RecordTypeId = altreTipologieRT;
            system.debug('preventivo da creare ' + prev);
        }

        try {
            insert docList;
            insert preventiviList;
            Set<String> newPreventiviList = new Set<String>();
            for (Z_Offerta__c prev : preventiviList) {
                newPreventiviList.add(prev.Id);
            }


            List<Z_Offerta__c> listaPrev = new List<Z_Offerta__c> ();
            List<String> fields = new List<String>(Z_Offerta__c.SObjectType.getDescribe().fields.getMap().keySet());
            String queryString = 'SELECT ' + String.join(fields, ',')
                    + ' ,Z_Listino__r.Z_Listino__c, Z_ListinoGG__r.Z_Listino__c, CloneFromPreventivoOpty__r.Sincronizzato__c, CloneFromPreventivoOpty__r.Opportunity__c '  /* BICSWITCHON aggiungere HW , Opportunity__r.Vendita_Diretta__c*/
                    + ' FROM Z_Offerta__c'
                    + ' WHERE Id in : newPreventiviList';
            listaPrev = Database.query(queryString);

            //List<Z_Offerta__c> listaPrev = [SELECT Id, CloneFromPreventivoOpty__c, Z_Listino__c, Z_ListinoGG__c , Z_Listino__r.Z_Listino__c, Z_ListinoGG__r.Z_Listino__c, Z_Listino_ID__c, Z_ListinoGG_ID__c  FROM Z_Offerta__c WHERE Id in : newPreventiviList];


            Boolean totalIsFuture = false;
            Map<String, String> oldNewOffertaIdMap = new Map<String, String>();
            Map<Id, Z_Offerta__c> idPrevMappa = new Map<Id, Z_Offerta__c>();
            for (Z_Offerta__c prev : listaPrev) {
                idPrevMappa.put(prev.Id, prev);
                oldNewOffertaIdMap.put(prev.Id, prev.CloneFromPreventivoOpty__c);
                if (docPrevsList.size() > 0) {
                    system.debug('nuovi ' + newPreventiviList);
                    for (ContentDocumentLink cdlp : docPrevsList) {
                        system.debug('cdlp ' + cdlp.LinkedEntityId + ' ' + prev.CloneFromPreventivoOpty__c);
                        if (cdlp.LinkedEntityId == prev.CloneFromPreventivoOpty__c) {
                            cdlp.Id = null;
                            cdlp.LinkedEntityId = prev.Id;
                            //cdlp.ShareType ='I';
                        }
                    }
                }
            }
            if (docPrevsList.size() > 0) {
                insert docPrevsList;
            }





            Boolean isFuture = goToPopolaGruppiRighe(oldNewOffertaIdMap, idPrevMappa, recordId);
            returnValue = isFuture;
        } catch (Exception e) {
            returnValue = false;
            system.debug('###catch::' + e.getmessage() + ' ' + e.getLineNumber());
            throw new aurahandledException(e.getmessage() + ' ' + e.getLineNumber());
        }
        return returnValue;
    }


    public static Boolean goToPopolaGruppiRighe(Map<String, String> oldNewOffertaIdMap, Map<Id, Z_Offerta__c> idPrevMappa, Id recordId) {
        Boolean returnValue = false;
        //VariabiliStatiche.runTrigger = false;
        Decimal minNumCS = Offerta__c.getInstance().MinNumRigheImporta__c;
        List<AggregateResult> countRighePreventivo = [SELECT count(Id) totRighe FROM Z_RigaOfferta__c Where Z_Offerta__c in :oldNewOffertaIdMap.values()];
        Decimal numeroRighe = (Decimal) countRighePreventivo[0].get('totRighe');
        Boolean isFuture = (numeroRighe >= minNumCS) ? true : false;

        if (isFuture) {
            popolaGruppiRigheFuture(oldNewOffertaIdMap, recordId);
            returnValue = true;
        } else {
            popolaGruppiRighe(oldNewOffertaIdMap, idPrevMappa, recordId);
        }

        return returnValue;
    }

    @future
    public static void popolaGruppiRigheFuture(Map<String, String> oldNewOffertaIdMap, Id recordId) {

        Set<String> idPrevs = oldNewOffertaIdMap.keySet();

        List<Z_Offerta__c> listaPrev = new List<Z_Offerta__c> ();
        List<String> fields = new List<String>(Z_Offerta__c.SObjectType.getDescribe().fields.getMap().keySet());
        String queryString = 'SELECT ' + String.join(fields, ',')
                + ' ,Z_Listino__r.Z_Listino__c, Z_ListinoGG__r.Z_Listino__c,CloneFromPreventivoOpty__r.Sincronizzato__c,CloneFromPreventivoOpty__r.Opportunity__c'/* BICSWITCHON aggiungere HW , Opportunity__r.Vendita_Diretta__c*/
                + ' FROM Z_Offerta__c'
                + ' WHERE Id in : idPrevs';
        listaPrev = Database.query(queryString);

        Map<Id, Z_Offerta__c> idPrevMappa = new Map<Id, Z_Offerta__c>();
        for (Z_Offerta__c prev : listaPrev) {
            idPrevMappa.put(prev.id, prev);
        }

        popolaGruppiRighe(oldNewOffertaIdMap, idPrevMappa, recordId);
    }

    public static void popolaGruppiRighe(Map<String, String> oldNewOffertaIdMap, Map<Id, Z_Offerta__c> idPrevMappa, Id recordId) {

        Opportunity opty = [SELECT Name,RecordTypeDevName__c FROM Opportunity WHERE Id = :recordId];

        //Estrazione famiglie dei prodotti speciali
        UserPermission__c userPermission = UserPermission__c.getInstance(Userinfo.getOrganizationId());
        Set<String> setProdFamiliesEditable = new Set<String>();
        if (userPermission.ProductFamiliesEditable__c != null)
            for (String family : userPermission.ProductFamiliesEditable__c.split(','))
                setProdFamiliesEditable.add(family.trim().toLowerCase());

        Set<Id> setIdProd = new Set<Id>();

        VariabiliStatiche.runTrigger = false;
        Set<Id> setRecalcPrezziBatch = new Set<Id>();
        //Set<String> oldPrevIdSet = oldNewOffertaIdMap.values();
        Set<String> oldPrevIdSet = new Set<String>(oldNewOffertaIdMap.values());

        String queryStringGroup = 'SELECT ' + Util.createQueryWritableFields(Schema.SObjectType.Z_Gruppo_offerta__c.fields.getMap()) + ' FROM Z_Gruppo_offerta__c WHERE Z_Offerta__c in :oldPrevIdSet';

        List<Z_Gruppo_offerta__c> gruppiList = new List<Z_Gruppo_offerta__c> ();

        for (Z_Gruppo_offerta__c gruppo : Database.query(queryStringGroup)) {
            Z_Gruppo_offerta__c nuovoGruppo = new Z_Gruppo_offerta__c();
            nuovoGruppo = gruppo.clone();
            nuovoGruppo.Z_DaInviare__c = false;
            nuovoGruppo.Z_Inviato__c = false;
            nuovoGruppo.Z_DataInvio__c = null;
            nuovoGruppo.Z_TotaleGGFinale__c = null;
            nuovoGruppo.Z_AccessoPost__c = null;
            nuovoGruppo.Z_ArrivoCavi__c = null;
            nuovoGruppo.Z_FormaSegreg__c = null;
            nuovoGruppo.Z_GradoProtezioneIP__c = null;
            nuovoGruppo.Z_NumPosizione__c = null;
            nuovoGruppo.Z_PosizMorset__c = null;
            nuovoGruppo.ExternalId__c = gruppo.Id;
            String myId = '';
            for (String newId : oldNewOffertaIdMap.keyset()) {
                if (oldNewOffertaIdMap.get(newId) == gruppo.Z_Offerta__c) {
                    myId = newId;
                    break;
                }
            }
            nuovoGruppo.Z_Offerta__c = myId;
            gruppiList.add(nuovoGruppo);
        }

        insert gruppiList;

        Map<Id, Id> oldOffertaGruppoMap = new Map<Id, Id>();
        for (Z_Gruppo_offerta__c nuovoGruppo : gruppiList) {
            oldOffertaGruppoMap.put(nuovoGruppo.ExternalId__c, nuovoGruppo.Id);
        }

        system.debug('oldOffertaGruppoMap ' + oldOffertaGruppoMap);

        String queryString = 'SELECT ' + Util.createQueryWritableFields(Schema.SObjectType.Z_RigaOfferta__c.fields.getMap()) + ' FROM Z_RigaOfferta__c WHERE Z_Offerta__c in :oldPrevIdSet';
        List<Z_RigaOfferta__c> righePrevList = new List<Z_RigaOfferta__c> ();
        system.debug('query per righe preventivo ' + queryString);
        for (Z_RigaOfferta__c rigaPrev : Database.query(queryString)) {
            Z_RigaOfferta__c rigaPreventivo = new Z_RigaOfferta__c();
            rigaPreventivo = rigaPrev.clone();
            rigaPreventivo.Z_GruppOfferta__c = null;
            rigaPreventivo.Z_PrezzoCommerciale__c = rigaPreventivo.Z_PrezzoVendita__c;
            rigaPreventivo.Z_ScontoCommerciale__c = 0; // BICSWT-897 rigaPreventivo.Z_Sconto__c;
            rigaPreventivo.Z_Datarisolutore__c = null;
            rigaPreventivo.Z_elaborazioneRisolutore__c = false;
            rigaPreventivo.Z_ErroreRisolutore__c = null;
            rigaPreventivo.Z_GruppOfferta__c = oldOffertaGruppoMap.get(rigaPrev.Z_GruppOfferta__c);
            if (!setIdProd.contains(rigaPreventivo.Z_Prodotto__c))
                setIdProd.add(rigaPreventivo.Z_Prodotto__c);

            String myId = '';
            for (String newId : oldNewOffertaIdMap.keyset()) {
                if (oldNewOffertaIdMap.get(newId) == rigaPrev.Z_Offerta__c) {
                    myId = newId;
                    break;
                }
            }
            rigaPreventivo.Z_Offerta__c = myId;
            system.debug('rigaPreventivo ' + rigaPreventivo);
            righePrevList.add(rigaPreventivo);
        }

        if (righePrevList.size() > 0) {

            List<Id> listIdPBStd = new List<Id>();
            List<Id> listIdEstList = new List<Id>();

            for (Id idOffNew : oldNewOffertaIdMap.keyset()) {

                Z_Offerta__c offN = idPrevMappa.get(idOffNew);//mapOffClone.get(idOffNew);

                if (offN.Z_Listino__c != null) {
                    listIdEstList.add(offN.Z_Listino__c);
                }
                if (offN.Z_ListinoGG__c != null) {
                    listIdEstList.add(offN.Z_ListinoGG__c);
                }
                if (offN.Z_Listino__r.Z_Listino__c != null) {
                    listIdPBStd.add(offN.Z_Listino__r.Z_Listino__c);
                }
                if (offN.Z_ListinoGG__r.Z_Listino__c != null) {
                    listIdPBStd.add(offN.Z_ListinoGG__r.Z_Listino__c);
                }

            }

            //Recupero il listino fornitori specificato nel custom setting
            Prodotto__c prodCs = Prodotto__c.getInstance();
            List<sObject> listsObjs = new List<sObject>();
            Offerta_Utils.RecuperaListinoFornitori(prodCS.Z_ListFornitori__c, listSObjs);

            Pricebook2 pbFornit;
            Z_Listino__c estListinoFornit;

            for (sObject sObj : listsObjs)
                if (sObj instanceOf Pricebook2) {     //Listino standard fornitori
                    pbFornit = (Pricebook2) sObj;
                    listIdPBStd.add(pbFornit.Id);
                } else if (sObj instanceOf Z_Listino__c) {   //Estensione listino standard fornitori
                    estListinoFornit = (Z_Listino__c) sObj;
                    listIdEstList.add(estListinoFornit.Id);
                }


            system.debug('popolaGruppiRighe listIdPBStd ' + listIdPBStd);
            system.debug('popolaGruppiRighe listIdEstList ' + listIdEstList);
            system.debug('popolaGruppiRighe setIdProd ' + setIdProd);
            system.debug('popolaGruppiRighe RT Articolo ' + Cost.RECORD_TYPE_ARTICOLO);

            //Estrazione prodotti e prezzi
            Map<Id, Product2> mapProd = new Map<Id, Product2>(
            [Select id, ProductCode, Z_Squadra__c, Z_Squadra__r.Name, Z_NON_BT_LG__c, Family, Z_Squadra__r.ProductCode, Z_Costo_produzione__c, Z_CostoUnitario__c, Z_CostoPDB__c,Z_Costo_PDB_Group__c, (Select Id, UnitPrice, Pricebook2Id From PricebookEntries where Pricebook2Id in :listIdPBStd and isActive = true), (Select Z_PrezzoVariabile__c From Estensioni_prezzi_prodotti__r where Z_Listino__c in :listIdEstList) From Product2 Where id in :setIdProd and RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO and IsActive = true]);

            //Scorrimento righe per valorizzazione prezzi
            Product2 prd = new Product2();
            Map<Id, PricebookEntry> mapPBE = new Map<Id, PricebookEntry>();
            Map<Id, Z_PricebookEntry__c> mapEstPBE = new Map<Id, Z_PricebookEntry__c>();
            String fam = '';

            List<integer> listPosProdInvalid = new List<integer>();
            integer i = 0;

            String res = '';
            Map<Id, Set<Id>> mapOffInvalidProductId = new Map<Id, Set<Id>>();
            Map<Id, String> mapIdOffRes = new Map<Id, String>();
            for (Z_RigaOfferta__c rigaOff : righePrevList) {

                Z_Offerta__c offNew = idPrevMappa.get(rigaOff.Z_Offerta__c);//mapOffClone.get(rigaOff.Z_Offerta__c);

                if (mapProd.containsKey(rigaOff.Z_Prodotto__c)) {

                    prd = mapProd.get(rigaOff.Z_Prodotto__c);
                    fam = String.isNotBlank(prd.Family) ? prd.Family.toLowerCase() : '';

                    if (!setRecalcPrezziBatch.contains(rigaOff.Z_Offerta__c))
                        setRecalcPrezziBatch.add(rigaOff.Z_Offerta__c);

                    ////Se il prodotto è speciale la copia è integrale, per cui non viene apportata alcuna modifica sulle righe
                    if (!setProdFamiliesEditable.contains(fam) || offNew.Z_Tipo__c == Cost.RP_SISTEMA_CATALOGO_ESTERO) {


                        mapPBE = new Map<Id, PricebookEntry>();
                        for (PricebookEntry currPbe : prd.PricebookEntries) {
                            mapPBE.put(currPbe.Pricebook2Id, currPbe);
                        }


                        mapEstPBE = new Map<Id, Z_PricebookEntry__c>(prd.Estensioni_prezzi_prodotti__r);

                        res = Offerta_Utils.applicaPrezziListinoBatch(prd, rigaOff, offNew, //Listino Fornitori
                                (pbFornit != null ? pbFornit.Id : null),
                                //Estensione lisitino Fornitori
                                (estListinoFornit != null ? estListinoFornit.Id : null), mapPBE, mapEstPBE);

                        //Seganalazione errore di prodotto non valido
                        if (res != null)
                            handleError(offNew, res, prd, listPosProdInvalid, i, mapOffInvalidProductId, mapIdOffRes);


                        rigaOff.Z_Costo__c = (prd.Z_Costo_produzione__c != null ? prd.Z_Costo_produzione__c : 0);
                        rigaOff.Z_CostoUdM__c = (prd.Z_CostoUnitario__c != null ? prd.Z_CostoUnitario__c : 0);


                        rigaOff.Z_Costo_PDB__c = prd.Z_CostoPDB__c;
                        rigaOff.Z_Costo_PDB_Group__c = prd.Z_Costo_PDB_Group__c;

                    } //if(!setProdFamiliesEditable.contains(fam))

                } else {

                    //Prodotto non più attivo
                    res = '[' + prd.productCode + '] non disponibile';
                    handleError(offNew, res, prd, listPosProdInvalid, i, mapOffInvalidProductId, mapIdOffRes);
                }

                i++;
            }//for(Z_RigaOfferta__c rigaOff:

            //Rimozione della clonazione delle righe non valide
            if (!listPosProdInvalid.isEmpty()) {

                integer size = listPosProdInvalid.size();
                for (integer k = 0; k < size; k++)
                    righePrevList.remove(listPosProdInvalid[k]);
            }

            if (!righePrevList.isEmpty()) {
                insert righePrevList;

                Map<Id, Z_RigaOfferta__c> mapRigaOffNew = new Map<Id, Z_RigaOfferta__c>(righePrevList);

                //Ricalcolo prezzi sulle offerte specifiche
                List<Z_RigaOfferta__c> listROUpd = new List<Z_RigaOfferta__c>();
                fam = '';
                for (Z_RigaOfferta__c rigaOff : [select id, Prezzo_Netto__c, Z_MargineMedioGG__c, Z_PrezzoListino__c, Z_PrezzoVendita__c, Z_PrezzoCommerciale__c, Z_Sconto__c, Z_ScontoCommerciale__c, Z_Prodotto__r.Family from Z_Rigaofferta__c where id in :righePrevList and Z_offerta__c in :setRecalcPrezziBatch]) {

                    fam = String.isNotBlank(rigaOff.Z_Prodotto__r.Family) ? rigaOff.Z_Prodotto__r.Family.toLowerCase() : '';


                    if (!rigaOff.Prezzo_Netto__c) {
                        Offerta_Utils.calcolaPrezzoVendita(rigaOff, rigaOff.Z_Sconto__c);
                    }
                    System.debug('LATRAP2 override qui');
                    rigaOff.Z_PrezzoCommerciale__c = Util_decimal.getFieldValue(rigaOff.Z_PrezzoVendita__c) * (1 - (Util_decimal.getFieldValue(rigaOff.Z_ScontoCommerciale__c) / 100));
                    rigaOff.Z_MargineMedioGG__c = mapRigaOffNew.get(rigaOff.Id).Z_MargineMedioGG__c;

                    listROUpd.add(rigaOff);
                    System.debug('LATRAP2 override qui 2 ' + rigaOff.Z_PrezzoCommerciale__c);
                }

                if (!listROUpd.isEmpty()) {
                    update listROUpd;
                }

                Email__c emCS = Email__c.getInstance();
                String emTemplate = emCS.ProdottiKOClonaOpty__c;
                List<EmailTemplate> etList = [SELECT id, developername FROM EmailTemplate WHERE developerName = :emTemplate];
                System.debug('mapIdOffRes ' + mapIdOffRes);

                if (etList.size() > 0 && mapIdOffRes.size() > 0) {

                    //String optyName = [SELECT Name FROM Opportunity WHERE Id = :recordId].Name;
                    EmailTemplate et = etList[0];
                    String totalWarning = '';
                    String warningError = '';
                    for (Id idOffNew : mapIdOffRes.keyset()) {

                        system.debug('prodotti scaduti');
                        Z_Offerta__c off = idPrevMappa.get(idOffNew);//mapOffClone.get(idOffNew);
                        //iswarning = true;
                        warningError = 'Prodotti scartati per offerta "' + off.Name + '"\n';
                        for (String prdMsg : mapIdOffRes.get(off.Id).split(';'))
                            warningError += '\t' + prdMsg + '\n';

                        //SystemMessage.messageWarning(warningError);


                        totalWarning += warningError + '\n\n';
                    }

                    system.debug('totalWarning ' + totalWarning);


                    Messaging.SingleEmailMessage mail;
                    List<Messaging.SingleEmailMessage> listMail = new List<Messaging.SingleEmailMessage>();
                    mail = new Messaging.SingleEmailMessage();
                    mail.setTargetObjectId(UserInfo.getUserId());
                    mail.setWhatId(recordId);
                    mail.setTemplateId(et.Id);
                    mail.setUseSignature(false);
                    mail.setSaveAsActivity(false);
                    listMail.add(mail);

                    String body = 'Lista Prodotti scartati:\n';
                    body += totalWarning;
                    Messaging.Emailfileattachment temp = new Messaging.Emailfileattachment();
                    temp.setBody(Blob.valueOf(body));
                    temp.setFileName('Scarti prodotti clonati ' + opty.Name + '.txt');
                    temp.setContentType('text/plain');
                    mail.setFileAttachments(new List<Messaging.Emailfileattachment>{
                            temp
                    });

                    if (!Test.isRunningTest())
                        Messaging.sendEmail(listMail);
                }

            }
            //insert righePrevList;


        }

        //BICSWITCHON POC4 Segnalazioni
        if(opty.RecordTypeDevName__c.contains('Cliente')){
            createOli(idPrevMappa,recordId,null);
        }

    }

    private static void handleError(Z_Offerta__c offNew, String res, Product2 prd, List<Integer> listPosProdInvalid, integer i, Map<Id, Set<Id>> mapOffInvalidProductId, Map<Id, String> mapIdOffRes) {

        // System.debug('handleError ' + offNew.Name + )
        Set<Id> setInvalProdId;

        if (!mapOffInvalidProductId.containsKey(offNew.Id)) {
            addError(offNew, res, mapIdOffRes);

            mapOffInvalidProductId.put(offNew.Id, new Set<Id>{
                    prd.Id
            });
        } else {
            setInvalProdId = mapOffInvalidProductId.get(offNew.Id);

            if (!setInvalProdId.contains(prd.Id)) {
                setInvalProdId.add(prd.Id);
                addError(offNew, res, mapIdOffRes);
            }
        }

        //Rilevamento righe da rimuovere
        if (!listPosProdInvalid.isEmpty()) {
            listPosProdInvalid.add(0, i);
        } else {
            listPosProdInvalid.add(i);
        }

    }

    private static void addError(Z_Offerta__c offNew, String res, Map<Id, String> mapIdOffRes) {

        if (!mapIdOffRes.containsKey(offNew.Id))
            mapIdOffRes.put(offNew.Id, res); else {
            res = mapIdOffRes.get(offNew.Id) + ';' + res;
            mapIdOffRes.put(offNew.Id, res);
        }
    }

    @AuraEnabled
    public static Map<String, String> getMapRecordType() {
        Map<String, String> idRT = new Map<String, String>();
        Map<String, Schema.RecordTypeInfo> mapRt = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName();
        for (String rt : mapRt.keySet()) {
            idRT.put(rt, mapRt.get(rt).recordTypeId);
        }
        return idRT;
    }

    public static void createOli(Map<Id, Z_Offerta__c> idPrevMappa, String recordId, String oldRecordId){
        List<String> listIdsPrev = new List<String>();
        List<Z_Offerta__c> listPrev = new List<Z_Offerta__c>();
        List<OpportunityLineItem> oliToInsert = new List<OpportunityLineItem>();
        String oldOptyId = '';
        if(idPrevMappa!=null){
            for(String idPrev : idPrevMappa.keySet()){
                Z_Offerta__c prev = idPrevMappa.get(idPrev);
                if(prev.CloneFromPreventivoOpty__r.Sincronizzato__c){
                    //listIdsPrev.add(idPrev);
                    listPrev.add(prev);
                    if(oldOptyId=='' || oldOptyId==null){
                        oldOptyId = prev.CloneFromPreventivoOpty__r.Opportunity__c;
                    }
                }
            }
            List<Z_RigaOfferta__c> righeList = new List<Z_RigaOfferta__c>();// [SELECT Prezzo_Netto__c, Z_PrezzoListino__c, Id, Name,Z_Offerta__r.Moltiplicatore__c*//*//*/BICSWITCHON*//*, Z_GruppOfferta__r.Z_QuadroMontatoCablato__c,
            //         Canvass__c, Z_CodiceProdotto__c, Z_Offerta__r.Name,  Z_Offerta__r.Z_Prezzo_Minimo__c, Z_Prodotto__r.Name, Z_Prodotto__c, Z_Offerta__c, Promozione__c,
            //         Z_Quantity__c, FamigliaNegoziazioneSottogruppo__c, Promozione__r.Prezzo_Netto__c, Promozione__r.Prezzo_Netto_GG__c, Promozione__r.Extra_Promo__c,
            //         MacroFamigliaName__c, Z_Offerta__r.Opportunity__r.Area__c, PrezzoPromo__c, Z_PrezzoVendita__c, Z_ListinoGG__c, Z_GruppOfferta__c, GeneratedOliType__c,
            //          *//*Z_Offerta__r.Opportunity__r.Vendita_Diretta__c, // BICSWITCHON aggiungere HW *//* Z_Offerta__r.Opportunity__r.Abilitazione_Canale__c,
            //         Z_TotaleVendita__c,  Z_Offerta__r.Opportunity__c, Z_TotaleListino__c, Z_Offerta__r.NegoziatoAdArticoli__c
            //FROM Z_RigaOfferta__c
            //WHERE Z_Offerta__c in: listIdsPrev];

            Utility__c utilityCS = Utility__c.getInstance();
            Integer limiteCount = Integer.valueOf(utilityCS.LimiteCount__c);
            Boolean isFuture = righeList.size()>limiteCount?true:false;
            oliToInsert = BS_UnisciPreventivi.oliCreationCore(listPrev,righeList,isFuture,recordId, false);

        }else{
            oldOptyId = oldRecordId;
        }

        if(oliToInsert==null){
            oliToInsert= new List<OpportunityLineItem>();
        }

        List<OpportunityLineItem> listaOli = new List<OpportunityLineItem> ();
        List<String> fields = new List<String>(OpportunityLineItem.SObjectType.getDescribe().fields.getMap().keySet());
        String queryString = 'SELECT ' + String.join(fields, ',')
                + ' FROM OpportunityLineItem'
                + ' WHERE OpportunityId = :oldOptyId ' ;
        listaOli = Database.query(queryString);


        for(OpportunityLineItem oli : listaOli){
            if(oli.OliByPrev__c=='' || oli.OliByPrev__c==null){

                oli.Id=null;
                oli.OpportunityId = recordId;
                oli.TotalPrice = null;
                oli.Erogata_Trattativa__c = false;
                System.debug('oli test ' +oli);
                oliToInsert.add(oli);
            }

        }
        System.debug('oli test ' +oliToInsert);
        insert oliToInsert;
    }
}