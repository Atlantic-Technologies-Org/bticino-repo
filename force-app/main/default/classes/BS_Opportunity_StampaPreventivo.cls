/*Apex Test Class: TEST_BS_Stampa   with sharing*/
global without sharing class  BS_Opportunity_StampaPreventivo {

    global class FileWr{
        @auraEnabled
        global String idFile{get;set;}
        @auraEnabled
        global String nomeParent{get;set;}
        @auraEnabled
        global String estensione{get;set;}
        @auraEnabled
        global String nomeFile{get;set;}
        @auraEnabled
        global Boolean bSelected{get;set;}

        global Integer compareTo(Object compareTo) {
            FileWr compareWr = (FileWr)compareTo;
            Integer returnValue = 0;
            if (nomeParent > compareWr.nomeParent) {
                returnValue = 1;
            }
            else if (nomeParent < compareWr.nomeParent) {
                returnValue = -1;
            }
            else if (nomeFile > compareWr.nomeFile) {
                returnValue = 1;
            }
            else if (nomeFile < compareWr.nomeFile) {
                returnValue = -1;
            }
            return returnValue;
        }
    }
    global class PreventiviWr{
        //@auraEnabled
        //String idOpportunity{get;set;}
        @auraEnabled
        global String idPreventivo{get;set;}
        @auraEnabled
        global String nomePreventivo{get;set;}
        @auraEnabled
        global String codicePreventivo{get;set;}
        @auraEnabled
        global String tipoPreventivo{get;set;}
        @auraEnabled
        global String tipoAggregazione{get;set;}
        @auraEnabled
        global String versionePreventivo{get;set;}
        @auraEnabled
        global Boolean bPreventivoIncluso{get;set;}
        @auraEnabled
        global Boolean bScontoFinale{get;set;}
        @auraEnabled
        global Boolean bQuantitaMinima{get;set;}
        @auraEnabled
        global Boolean bQuantita{get;set;}
        @auraEnabled
        global Boolean bPrezzoFinale{get;set;}
        @auraEnabled
        global Boolean bNonFruibile{get;set;}
        @auraEnabled
        global Boolean bListino{get;set;}
        @auraEnabled
        global Boolean bTrasformazione{get;set;}
        @auraEnabled
        global Boolean bPosizione{get;set;}
        @auraEnabled
        global Boolean bWantGestioneLotti{get;set;}

        @auraEnabled
        global Boolean bDettaglioArticoli{get;set;}
        @auraEnabled
        global Boolean bSommarioQuadri{get;set;}
        @auraEnabled
        global Boolean bNote{get;set;}
        @auraEnabled
        global Boolean bPrezzoNetto{get;set;}
        @auraEnabled
        global Boolean bVisualizzaPrezzoElenco{get;set;}
        @auraEnabled
        global Boolean bVisualizzaArticoli{get;set;}
        @auraEnabled
        global Boolean bVisualizzaArticoliLite{get;set;}
        @auraEnabled
        global Boolean bDettaglioArticoliLite{get;set;}



    }

    @AuraEnabled /*@future(callout=true)*/
    global static void saveOppPDF(String parameterId,String parString,String accId,String sNegoziazione){
        System.debug('##MIRKO:::sNegoziazione::'+sNegoziazione);
        Datetime ora = Datetime.now();
        String ore = ''+ora.hour();
        String minute = ''+ora.minute();
        String day = ''+ora.day();
        String month = ''+ora.month();
        if(ora.minute() < 10){
            minute = '0'+ora.minute();
        }
        if(ora.hour() < 10){
            ore = '0'+ora.hour();
        }
        if(ora.day() < 10){
            day = '0'+ora.day();
        }
        if(ora.month() < 10){
            month = '0'+ora.month();
        }



        PageReference pdfPage = new PageReference('/apex/BS_OpportunityStampa');

        //PageReference pdfPage = new PageReference('https://doverdigitalprinting--full--c.cs79.visual.force.com/apex/PrintOpportunity?selectedLanguage=it&Id=0061h000005tg5UAAQ');

        pdfPage.getParameters().put('parString', parString);
        pdfPage.getParameters().put('selectedAccountId', accId);
        pdfPage.getParameters().put('oppId',parameterId);
        pdfPage.getParameters().put('sNegoziazione',sNegoziazione);

        //pdfPage.getHeaders().put('content-disposition','attachment; filename=TestPDF.pdf');
        //PageReference pdfPage = new PageReference('/apex/BS_OpportunityStampa?parString='+parString+'&selectedAccountId='+accId+'&oppId='+parameterId);
        //Blob pdfBlob = !Test.isRunningTest()? Cost.pageRefContent: Blob.valueOf('test');
        Blob pdfBlob = !Test.isRunningTest()? pdfPage.getContent(): Blob.valueOf('test');
        //Blob pdfBlob = !Test.isRunningTest()? pdfPage.getContentAsPdf(): Blob.valueOf('test');
        //System.debug('ftDebug get stringvalueof ' + String.valueof(pdfPage.getContentasPdf()));
        //System.debug('encod ' + EncodingUtil.base64Encode(pdfPage.getContentasPdf()));
        //System.debug('ftDebug get stringvalueof ' + pdfPage.getContent().toString());
        //System.debug(EncodingUtil.base64Encode(csvBlob);
        List<Opportunity> listOpp = [SELECT Id,Name,Codice_Opportunita__c,VersioneStampaPreventivo__c FROM Opportunity WHERE Id=:parameterId];
        String documentTitle = '';
        if(!listOpp.isEmpty()){
            documentTitle = listOpp[0].Codice_Opportunita__c + '_'+ora.year()+''+month+''+day+'T'+ore+''+minute;

            ContentVersion conVer = new ContentVersion();
            conVer.ContentLocation = 'S'; // S specify this document is in SF, use E for external files
            conVer.PathOnClient = documentTitle+'.pdf'; // The files name, extension is very important here which will help the file in preview.
            conVer.Title = documentTitle+'.pdf'; // Display name of the files
            conVer.VersionData = pdfBlob;
            insert conVer;
            Id conDoc = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:conVer.Id].ContentDocumentId;
            ContentDocumentLink cDe = new ContentDocumentLink();
            cDe.ContentDocumentId = conDoc;
            cDe.LinkedEntityId = parameterId; // you can use objectId,GroupId etc
            cDe.ShareType = 'I'; // Inferred permission, checkout description of ContentDocumentLink object for more details
            cDe.Visibility = 'AllUsers';
            insert cDe;

            Cost.pageRefContent = null;

            if(listOpp[0].VersioneStampaPreventivo__c == null){listOpp[0].VersioneStampaPreventivo__c = 1;}
            else{listOpp[0].VersioneStampaPreventivo__c=(Integer)listOpp[0].VersioneStampaPreventivo__c + 1;}

            update listOpp;
        }
    }
    @auraEnabled
    global static Boolean getFTC(){
        Profile prof = [SELECT Id,Name FROM Profile WHERE Id =: UserInfo.getProfileId()];
        Boolean isFtc = false;
        String profName = prof.Name;
        if(profName.contains('FTC')){
            isFtc = true;
        }
        return isFtc;
    }
    @auraEnabled
    global static void updateOpportunity(String parameterId,String oggettoOff){
        Opportunity opp = [SELECT Id,OggettoOfferta__c,VersioneStampaPreventivo__c,Codice_Opportunita__c FROM Opportunity WHERE Id =: parameterId];
        opp.OggettoOfferta__c = oggettoOff;
        update opp;
    }
    @auraEnabled
    global static Opportunity getOpportunity(String parameterId){
        return [SELECT Id,Name,OggettoOfferta__c,Codice_Opportunita__c FROM Opportunity WHERE Id =: parameterId];
    }
    @auraEnabled
    global static List<PreventiviWr> getPreventiviWr(String parameterId){
        Profile prof = [SELECT Id,Name FROM Profile WHERE Id =: UserInfo.getProfileId()];
        Boolean isFtc = false;
        String profName = prof.Name;
        if(profName.contains('FTC')){
            isFtc = true;
        }
        List<Z_Offerta__c> listOff = new List<Z_Offerta__c>();
        List<OpportunityStampaPreventivo__mdt> listMdt = new List<OpportunityStampaPreventivo__mdt>();

        listMdt = [SELECT Id,MasterLabel,TipoAggregazione__c,ScontoFinale__c,QuantitaMinima__c,Quantita__c,
                   PrezzoFinale__c,NonFornibile__c,Listino__c,PrezzoTrasformazione__c,Posizione__c,GestioneLotti__c
                   FROM OpportunityStampaPreventivo__mdt];
        listOff = [SELECT Id, Name,Z_Tipo__c,Z_NomeUnivoco__c,VersionePreventivo__c,Z_Stato__c
                   FROM Z_Offerta__c
                   WHERE Opportunity__c =: parameterId ];
        List<PreventiviWr> ret = new List<PreventiviWr>();
        for(Z_Offerta__c myPrev : listOff){
            for(OpportunityStampaPreventivo__mdt myMDT : listMdt){
                if(myMDT.MasterLabel == myPrev.Z_Tipo__c){
                    PreventiviWr recordRet = new PreventiviWr();
                    //recordRet.idOpportunity = parameterId;
                    recordRet.idPreventivo = myPrev.Id;
                    recordRet.nomePreventivo = myPrev.Z_NomeUnivoco__c+' '+myPrev.Z_Stato__c;
                    recordRet.codicePreventivo = myPrev.Z_NomeUnivoco__c;
                    recordRet.tipoPreventivo = myPrev.Z_Tipo__c;
                    Decimal vers = myPrev.VersionePreventivo__c;
                    Integer intVer = 1;
                    if(vers!=null){intVer = vers.intValue();}
                    if(intVer>=100){recordRet.versionePreventivo=''+intVer;}else if(intVer<100 && intVer>=10){recordRet.versionePreventivo='0'+intVer;}else{recordRet.versionePreventivo='00'+intVer;}
                    recordRet.tipoAggregazione = myMDT.TipoAggregazione__c;
                    recordRet.bScontoFinale = myMDT.ScontoFinale__c;
                    recordRet.bQuantitaMinima = myMDT.QuantitaMinima__c;
                    recordRet.bQuantita = myMDT.Quantita__c;
                    recordRet.bPrezzoFinale = myMDT.PrezzoFinale__c;
                    recordRet.bNonFruibile = myMDT.NonFornibile__c;
                    recordRet.bListino = myMDT.Listino__c;
                    recordRet.bPosizione = myMDT.Posizione__c;
                    recordRet.bWantGestioneLotti = myMDT.GestioneLotti__c;
                    if(myMDT.MasterLabel == 'Catalogo Estero' && isFtc){
                        recordRet.bListino = false;
                        recordRet.bScontoFinale = false;
                    }
                    recordRet.bTrasformazione = myMDT.PrezzoTrasformazione__c;
                    recordRet.bPreventivoIncluso = true;
                    ret.add(recordRet);
                }
            }
        }
        system.debug('###MIRKO::ret::'+ret);
        return ret;
    }
    @AuraEnabled
    public static List<FileWr> selectFile(String parameterId,String parString){
        Opportunity opp = [SELECT Id,Codice_Opportunita__c FROM Opportunity WHERE Id =: parameterId];
        List<PreventiviWr> listPreWr = (List<PreventiviWr>)JSON.deserialize(parString,List<PreventiviWr>.class);
        List<ContentDocumentLink> listCont = new List<ContentDocumentLink>();
        List<ContentDocument> listFile = new List<ContentDocument>();
        Set<Id> setParentId = new Set<Id>();
        Map<Id,String> mapPrevIdName = new Map<Id,String>();
        Map<Id,String> mapConDocIdName = new Map<Id,String>();
        Set<Id> setContentDocId = new Set<Id>();
        List<FileWr> ret = new List<FileWr>();
        for(PreventiviWr myPrev : listPreWr){
            setParentId.add(myPrev.idPreventivo);
            mapPrevIdName.put(myPrev.idPreventivo,myPrev.nomePreventivo);
        }
        mapPrevIdName.put(parameterId,opp.Codice_Opportunita__c);
        setParentId.add(parameterId);
        if(!setParentId.isEmpty()){
            listCont = [SELECT ContentDocumentId,LinkedEntityId FROM ContentDocumentLink
                        WHERE LinkedEntityId IN: setParentId AND IsDeleted = false];

        }
        for(ContentDocumentLink myConDocLink : listCont){
            setContentDocId.add(myConDocLink.ContentDocumentId);
            mapConDocIdName.put(myConDocLink.ContentDocumentId,mapPrevIdName.get(myConDocLink.LinkedEntityId));
        }

        if(!listCont.isEmpty()){
            listFile = [SELECT ContentSize,FileExtension,Id,ParentId,Title FROM ContentDocument
                        WHERE Id IN: setContentDocId AND IsDeleted = false];
        }



        for(ContentDocument myFile : listFile){
            FileWr recordRet = new FileWr();
            recordRet.idFile=myFile.Id;
            recordRet.nomeParent=mapConDocIdName.get(myFile.Id);
            recordRet.estensione=myFile.FileExtension;
            recordRet.nomeFile=myFile.Title;
            recordRet.bSelected=false;
            ret.add(recordRet);
        }
        return ret;
    }
    @AuraEnabled
    public static void sendEmailClose(String parameterId,String listA,String listCC, String obj, String description, String parString){
        List<FileWr> listFileWr = (List<FileWr>)JSON.deserialize(parString,List<FileWr>.class);
        Set<Id> setFileId = new Set<Id>();
        List<ContentVersion> listBody = new List<ContentVersion>();
        Map<Id,Blob> mapFileBody = new Map<Id,Blob>();
        Boolean hasAttach = false;

        List<String> toAllAddress = new List<String>();
        List<String> ccAllAddress = new List<String>();
        List<String> bccAllAddress = new List<String>();

        if(string.isNotBlank(listA)){
            listA = listA.trim();
            listA=listA.replaceAll('<','');
            listA=listA.replaceAll('>','');
            listA=listA.replaceAll(';',',');
            toAllAddress = listA.split(',');

        }
        if(string.isNotBlank(listCC)){
            listCC = listCC.trim();
            listCC=listCC.replaceAll('<','');
            listCC=listCC.replaceAll('>','');
            listCC=listCC.replaceAll(';',',');
            ccAllAddress = listCC.split(',');
        }

        for(FileWr myFile : listFileWr){
            setFileId.add(myFile.idFile);
        }
        if(!setFileId.isEmpty()){
            listBody = [SELECT VersionData,ContentDocumentId FROM ContentVersion WHERE ContentDocumentId IN: setFileId];
        }
        for(ContentVersion myBody : listBody){
            mapFileBody.put(myBody.ContentDocumentId,myBody.VersionData);
        }

        List<Messaging.Emailfileattachment> fileAttachments = new List<Messaging.Emailfileattachment>();
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

        for(FileWr myFile : listFileWr){
            Messaging.Emailfileattachment efa = new Messaging.Emailfileattachment();
            efa.setFileName(myFile.nomeFile);
            efa.setBody(mapFileBody.get(myFile.idFile));
            fileAttachments.add(efa);
            hasAttach = true;
        }
        if(hasAttach){
            mail.setFileAttachments(fileAttachments);
        }
        mail.setToAddresses(toAllAddress);
        if(!ccAllAddress.isEmpty()){
            mail.setCcAddresses(ccAllAddress);
        }
        mail.setSubject(obj);
        mail.setBccSender(true);
        mail.setUseSignature(false);
        mail.setWhatId(parameterId);
        mail.setHtmlBody(description);
        try{
            Messaging.SendEmailResult [] r = Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
        catch(Exception e){
            system.debug('##AIUTO:::'+e.getMessage());
        }

    }
}