/**
 *   Autore:            Mirko Simone Marinelli
 *   Data creazione:    -
 *   Descrizione:       Controllore Apex componente lightning BS_ImportaPreventivo
 *   Classi di test:    TEST_BS_ImportaPreventivo
 *
**/
global class BS_ImportaPreventivo {
    
    global class PrevWr{
        @auraEnabled
        global String idPreventivo{get;set;}
        @auraEnabled
        global Boolean bSelezionato{get;set;}
        @auraEnabled
        global Boolean bSelezionabile{get;set;}
        @auraEnabled
        global String codicePreventivo{get;set;}
        @auraEnabled
        global String statoPreventivo{get;set;}
        @auraEnabled
        global String tipoPrev{get;set;}
        @auraEnabled
        global String nomeOpp{get;set;}
        @auraEnabled
        global String note{get;set;}
    }
    @auraEnabled
    global static Boolean countRighe(String importPrevId){
        Boolean ret = false;
        Decimal numberRighe = 0;
        Decimal minNum  = Offerta__c.getInstance().MinNumRigheImporta__c;
        system.debug('##MIRKO min num::'+minNum);
        system.debug('##MIRKO numRighe::'+numberRighe);
        List<AggregateResult> aggRet = [SELECT Count(Id) numero FROM Z_RigaOfferta__c Where Z_Offerta__c =: importPrevId];
        numberRighe = (Decimal)aggRet[0].get('numero');
        if(numberRighe>=minNum)
            ret = true;
        return ret;
    }
    
    //23/09/2020:ABorsani:added for Modifiche a flusso di preventivazione RTA
    global static Map<String,String> addPicklistItem(String value, String label){
        
        Map<String,String> picklistValue = new Map<String,String>();
        picklistValue.put('value',value);
        picklistValue.put('label',label);
        
        return picklistValue;
    }
    //
    
    @auraEnabled
    global static List<Map<String,String>> getTipoList(){
        
        Schema.DescribeFieldResult fieldResult = Z_Offerta__c.Z_Tipo__c.getDescribe();
        
        List<Map<String,String>> resultList = new List<Map<String,String>>();
        
        List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
        
        for( Schema.PicklistEntry v : values) {
            
            //23/09/2020:ABorsani:generating picklist item in method - Modifiche a flusso di preventivazione RTA
            resultList.add(addPicklistItem(v.getValue(), v.getLabel()));
            //
        }
        
        //23/09/2020:ABorsani:added to create empty item - Modifiche a flusso di preventivazione RTA
        resultList.add(0, addPicklistItem('', ''));
        //
        
        return resultList;
    }
    
    @auraEnabled
    global static Z_Offerta__c getOfferta2Import(String offId){
        return [SELECT Id,Z_Listino_ID__c FROM Z_Offerta__c WHERE Id =: offId];
    }
    @auraEnabled
    global static Z_Offerta__c getOfferta(String offId){
        return [SELECT Id,Z_Stato__c,Z_Tipo__c,Importato__c FROM Z_Offerta__c WHERE Id =: offId];
    }
    @auraEnabled
    global static List<PrevWr> ricercaPreventivo(String codeName,String sTipo, String prevId){
        
        List<Opportunity> listOpp = new List<Opportunity>();
        List<Z_Offerta__c> listPrev = new List<Z_Offerta__c>();
        List<PrevWr> listRet = new List<PrevWr>();
        Set<Id> setOppId = new Set<Id>();
        String sStato = Cost.OFFERTA_STAGE_InLavorazione;
        String queryOpportunity = 'SELECT Id,Name FROM Opportunity WHERE (Name LIKE \'%' + codeName + '%\' OR Codice_Opportunita__c LIKE \'%' + codeName + '%\') LIMIT 999';
        String queryPrev = '';
        
        //AND Name LIKE \'%' + prev + '%\'
        if(string.isNotBlank(codeName)){
            listOpp = Database.query(queryOpportunity);
        }
        for(Opportunity myOpp : listOpp){
            setOppId.add(myOpp.Id);
        }
        
        if(!setOppId.isEmpty() && string.isNotBlank(sTipo)){
            queryPrev = 'SELECT Id,Name,Z_Richiedente__c,Z_Stato__c,Z_DescrizioneRichiesta__c,Z_Tipo__c,Z_NomeUnivoco__c,Z_Listino_ID__c,Opportunity__r.Name FROM Z_Offerta__c WHERE Opportunity__c IN: setOppId AND (Z_NomeUnivoco__c LIKE \'%' + codeName + '%\' OR Name LIKE \'%' + codeName + '%\') AND Id <>: prevId AND Z_Tipo__c =: sTipo ORDER BY Name DESC LIMIT 999';
        }
        else if(!setOppId.isEmpty() && string.isBlank(sTipo)){
            queryPrev = 'SELECT Id,Name,Z_Richiedente__c,Z_Stato__c,Z_DescrizioneRichiesta__c,Z_Tipo__c,Z_NomeUnivoco__c,Z_Listino_ID__c,Opportunity__r.Name FROM Z_Offerta__c WHERE Opportunity__c IN: setOppId AND (Z_NomeUnivoco__c LIKE \'%' + codeName + '%\' OR Name LIKE \'%' + codeName + '%\') AND Id <>: prevId ORDER BY Name DESC LIMIT 999';
        
        }
        else if(setOppId.isEmpty() && string.isNotBlank(sTipo)){
            queryPrev = 'SELECT Id,Name,Z_Richiedente__c,Z_Stato__c,Z_DescrizioneRichiesta__c,Z_Tipo__c,Z_NomeUnivoco__c,Z_Listino_ID__c,Opportunity__r.Name FROM Z_Offerta__c WHERE (Z_NomeUnivoco__c LIKE \'%' + codeName + '%\' OR Name LIKE \'%' + codeName + '%\') AND Id <>: prevId AND Z_Tipo__c =: sTipo ORDER BY Name DESC LIMIT 999';
        }
        else{
            queryPrev = '';
        }
        if(string.isNotBlank(queryPrev)){
            listPrev = Database.query(queryPrev);
        }
        
        for(Z_Offerta__c myOfferta : listPrev){
            PrevWr recRet = new PrevWr();
            recRet.idPreventivo = myOfferta.Id;
            recRet.bSelezionato = false;
            recRet.bSelezionabile = true;
            recRet.note = '';
            if(myOfferta.Z_Listino_ID__c == null){recRet.bSelezionabile = false;recRet.note = 'Il listino NON è valido.';}
            recRet.codicePreventivo = myOfferta.Z_NomeUnivoco__c;
            recRet.tipoPrev = myOfferta.Z_Tipo__c;
            recRet.statoPreventivo = myOfferta.Z_Stato__c;
            recRet.nomeOpp = myOfferta.Opportunity__r.Name;
            listRet.add(recRet);
        }
        
        return listRet;
    }
    @auraEnabled
    global static void import(String sourcePrevId, String importPrevId, Boolean bCount){
    if(bCount){importaPreventivoFuture(sourcePrevId,importPrevId);}
else{importaPreventivo(sourcePrevId,importPrevId);}

}

global static Boolean goToPopolaGruppiRighe(Map<String,String> oldNewOffertaIdMap){
Boolean returnValue = false;
//VariabiliStatiche.runTrigger = false;
Decimal minNumCS  = Offerta__c.getInstance().MinNumRigheImporta__c;
List<AggregateResult> countRighePreventivo = [SELECT count(Id) totRighe FROM Z_RigaOfferta__c Where Z_Offerta__c in :oldNewOffertaIdMap.values()];
Decimal numeroRighe = (Decimal)countRighePreventivo[0].get('totRighe');
Boolean isFuture = (numeroRighe>=minNumCS)?true:false;

if(isFuture){
popolaGruppiRigheFuture(oldNewOffertaIdMap);
returnValue = true;
}
else {
popolaGruppiRighe(oldNewOffertaIdMap);
}

return returnValue;
}

@future
global static void popolaGruppiRigheFuture(Map<String,String> oldNewOffertaIdMap){
popolaGruppiRighe(oldNewOffertaIdMap);
}

global static void popolaGruppiRighe(Map<String,String> oldNewOffertaIdMap){
VariabiliStatiche.runTrigger = false;
//Set<String> oldPrevIdSet = oldNewOffertaIdMap.values();
Set<String> oldPrevIdSet = new Set<String>(oldNewOffertaIdMap.values());

String queryStringGroup = 'SELECT '+Util.createQueryWritableFields(Schema.SObjectType.Z_Gruppo_offerta__c.fields.getMap())+' FROM Z_Gruppo_offerta__c WHERE Z_Offerta__c in :oldPrevIdSet';

List<Z_Gruppo_offerta__c> gruppiList = new List<Z_Gruppo_offerta__c> ();

for(Z_Gruppo_offerta__c gruppo:Database.query(queryStringGroup)){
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
for(String newId : oldNewOffertaIdMap.keyset()){
if(oldNewOffertaIdMap.get(newId)==gruppo.Z_Offerta__c){
myId = newId;
break;
}
}
nuovoGruppo.Z_Offerta__c =myId;
gruppiList.add(nuovoGruppo);
}

insert gruppiList;

Map<Id,Id> oldOffertaGruppoMap = new Map<Id,Id>();
for(Z_Gruppo_offerta__c nuovoGruppo : gruppiList){
oldOffertaGruppoMap.put(nuovoGruppo.ExternalId__c,nuovoGruppo.Id);
}

system.debug('oldOffertaGruppoMap ' + oldOffertaGruppoMap);

String queryString = 'SELECT '+ Util.createQueryWritableFields(Schema.SObjectType.Z_RigaOfferta__c.fields.getMap())+' FROM Z_RigaOfferta__c WHERE Z_Offerta__c in :oldPrevIdSet';
List<Z_RigaOfferta__c> righePrevList = new List<Z_RigaOfferta__c> ();
system.debug('query per righe preventivo ' + queryString);
for(Z_RigaOfferta__c rigaPrev: Database.query(queryString)){
Z_RigaOfferta__c rigaPreventivo = new Z_RigaOfferta__c();
rigaPreventivo = rigaPrev.clone();
rigaPreventivo.Z_GruppOfferta__c = null;
rigaPreventivo.Z_PrezzoCommerciale__c = rigaPreventivo.Z_PrezzoVendita__c;
rigaPreventivo.Z_ScontoCommerciale__c = rigaPreventivo.Z_Sconto__c;
rigaPreventivo.Z_Datarisolutore__c = null;
rigaPreventivo.Z_elaborazioneRisolutore__c = false;
rigaPreventivo.Z_ErroreRisolutore__c = null;
rigaPreventivo.Z_GruppOfferta__c = oldOffertaGruppoMap.get(rigaPrev.Z_GruppOfferta__c);

String myId = '';
for(String newId : oldNewOffertaIdMap.keyset()){
if(oldNewOffertaIdMap.get(newId)==rigaPrev.Z_Offerta__c){
myId = newId;
break;
}
}
rigaPreventivo.Z_Offerta__c= myId;
system.debug('rigaPreventivo ' + rigaPreventivo);
righePrevList.add(rigaPreventivo);
}
if(righePrevList.size()>0){
insert righePrevList;
}
}


@future
global static void importaPreventivoFuture(String sourcePrevId, String importPrevId){
importaPreventivo(sourcePrevId,importPrevId);
}

global static void importaPreventivo(String sourcePrevId, String importPrevId){
try{
VariabiliStatiche.runTrigger = false;
Z_Offerta__c prevSource = [SELECT Importato__c, Sistema_Origine__c, Id FROM Z_Offerta__c WHERE Id =: sourcePrevId];
prevSource.Importato__c = true;


update prevSource;
//String ret = '';
Z_Offerta__c offSource = null;
Z_Offerta__c offImport = null;
List<Id> queryId = new List<Id>();
List<Z_Gruppo_offerta__c> gruppi2Delete = new List<Z_Gruppo_offerta__c>();

//List<CustGrpRighe> listCustGrp = new List<CustGrpRighe>();
//List<Z_Gruppo_offerta__c> listGrpOff = new List<Z_Gruppo_offerta__c>();
Map<Id,Id> mapGroupOldNew = new Map<Id,Id>();
//Map<Id,Product2> mapProd = new Map<Id,Product2>();//TOLTO PERCHE' NON AGGIORNIAMO IL PREZZO
//Id estListId = null;
//Map<Id,Id> mapEstListPb = new Map<Id,Id>();//{selOff.Z_Listino__c=>selOff.Z_Listino_ID__c};

queryId.add(sourcePrevId);
queryId.add(importPrevId);
String queryOff = 'SELECT Z_Listino_ID__c,'+Util.createQueryWritableFields(Schema.SObjectType.Z_Offerta__c.fields.getMap())+' FROM Z_Offerta__c WHERE id IN : queryId';
List<Z_Offerta__c> offList = Database.query(queryOff);
for(Z_Offerta__c myOff : offList){
if(myOff.Id == sourcePrevId){offSource = myOff;}else{offImport=myOff;}
}
if(offSource != null && offImport != null){
//estListId = offImport.Z_Listino__c;
//mapEstListPb.put(offImport.Z_Listino__c,offImport.Z_Listino_ID__c);
//recuperaGrpRigOff(offImport, listCustGrp, listGrpOff/*, mapProd, estListId, mapEstListPb*/);



gruppi2Delete = [SELECT Id FROM Z_Gruppo_offerta__c WHERE Z_offerta__c=:sourcePrevId];
if(!gruppi2Delete.isEmpty()){
delete gruppi2Delete;
}
copiaCampiTestataOfferta(offSource,offImport);
inserisciGruppi(offImport,offSource,mapGroupOldNew);
inserisciRighe(offImport,offSource,mapGroupOldNew);

List<Sistema_Origine_Labels__mdt> solList= [SELECT OrigineImportaBIC__c FROM Sistema_Origine_Labels__mdt WHERE DeveloperName = 'OriginiValues'];
prevSource.Sistema_Origine__c = solList[0].OrigineImportaBIC__c;
//inserisciGruppiRigheOfferta(offSource, listCustGrp, listGrpOff/*, mapProd*/);
prevSource.Importato__c = false;
update prevSource;
//VariabiliStatiche.runTrigger = true;
}
}
catch(Exception e){}
finally{VariabiliStatiche.runTrigger = true;}
}
global static void inserisciGruppi(Z_Offerta__c off,Z_Offerta__c offSource, Map<Id,Id> mapGroupOldNew){
List<Z_Gruppo_offerta__c> group2cycle = new List<Z_Gruppo_offerta__c>();
String off2ImpId = off.Id;
String offSourceId = offSource.Id;
String query = 'SELECT '+Util.createQueryWritableFields(Schema.SObjectType.Z_Gruppo_offerta__c.fields.getMap())+' FROM Z_Gruppo_offerta__c WHERE Z_Offerta__c=:off2ImpId';
group2cycle = Database.query(query);
List<Z_Gruppo_offerta__c> listNewGroup = new List<Z_Gruppo_offerta__c> ();
for(Z_Gruppo_offerta__c grpOff:group2cycle){
Z_Gruppo_offerta__c grpNew = new Z_Gruppo_offerta__c();
grpNew = grpOff.clone();
grpNew.Z_Offerta__c = offSourceId;
grpNew.Z_DaInviare__c = false;
grpNew.Z_Inviato__c = false;
grpNew.Z_DataInvio__c = null;
grpNew.Z_TotaleGGFinale__c = null;
grpNew.Z_AccessoPost__c = null;
grpNew.Z_ArrivoCavi__c = null;
grpNew.Z_FormaSegreg__c = null;
grpNew.Z_GradoProtezioneIP__c = null;
grpNew.Z_NumPosizione__c = null;
grpNew.Z_PosizMorset__c = null;
grpNew.ExternalId__c = grpOff.Id;
listNewGroup.add(grpNew);
}
insert listNewGroup;
for(Z_Gruppo_offerta__c myNewGroup : listNewGroup){
mapGroupOldNew.put(myNewGroup.ExternalId__c,myNewGroup.Id);
}
}
global static void inserisciRighe(Z_Offerta__c off,Z_Offerta__c offSource,Map<Id,Id> mapGroupOldNew){
String off2ImpId = off.Id;
String offSourceId = offSource.Id;
List<Z_RigaOfferta__c> righe2cycle = new List<Z_RigaOfferta__c>();
String query = 'SELECT '+ Util.createQueryWritableFields(Schema.SObjectType.Z_RigaOfferta__c.fields.getMap())+' FROM Z_RigaOfferta__c WHERE Z_Offerta__c =: off2ImpId';
righe2cycle = Database.query(query);
List<Z_RigaOfferta__c> listNewRows = new List<Z_RigaOfferta__c> ();
for(Z_RigaOfferta__c rowOff:righe2cycle){
Z_RigaOfferta__c rowNew = new Z_RigaOfferta__c();
rowNew = rowOff.clone();
rowNew.Z_GruppOfferta__c = null;
rowNew.Z_Offerta__c = null;
rowNew.Z_PrezzoCommerciale__c = rowNew.Z_PrezzoVendita__c;
rowNew.Z_ScontoCommerciale__c = rowNew.Z_Sconto__c;
rowNew.Z_Datarisolutore__c = null;
rowNew.Z_elaborazioneRisolutore__c = false;
rowNew.Z_ErroreRisolutore__c = null;
rowNew.Z_Offerta__c= offSourceId;
rowNew.Z_GruppOfferta__c = mapGroupOldNew.get(rowOff.Z_GruppOfferta__c);
listNewRows.add(rowNew);
}
if(!listNewRows.isEmpty()){
insert listNewRows;


//update listNewRows;
}


}



/*
    global static void recuperaGrpRigOff(Z_Offerta__c off, List<CustGrpRighe> listCustGrp,List<Z_Gruppo_offerta__c> listGrpOff){ //, Map<Id,Product2> mapProd,Id estListId, Map<Id,Id> mapEstListPb

        CustGrpRighe tmpCustGrpRiga;

        //Set<Id> setIdProd = new Set<Id>();
        List<Z_RigaOfferta__c> tmpListRigaOff;
        List<Z_Gruppo_offerta__c> group2cycle = new List<Z_Gruppo_offerta__c>();
        //List<Product2> prod2cycle = new List<Product2>();

        //Recupero i gruppi e le righe del'offerta
        String offId = off.Id;
        String query = 'SELECT '+Util.createQueryWritableFields(Schema.SObjectType.Z_Gruppo_offerta__c.fields.getMap())+', (Select '+ Util.createQueryWritableFields(Schema.SObjectType.Z_RigaOfferta__c.fields.getMap())+' From Righe_offerta__r order by Z_posizione__c) FROM Z_Gruppo_offerta__c WHERE Z_Offerta__c=:offId';

        group2cycle = Database.query(query);
        for(Z_Gruppo_offerta__c grp: group2cycle){
            tmpCustGrpRiga = new CustGrpRighe(grp);
            listCustGrp.add(tmpCustGrpRiga);

            tmpListRigaOff = grp.Righe_offerta__r;

            //for(Z_RigaOfferta__c rigaOff: tmpListRigaOff)
                //if(!setIdProd.contains(rigaOff.Z_Prodotto__c))
                    //setIdProd.add(rigaOff.Z_Prodotto__c);


            listGrpOff.add(tmpCustGrpRiga.grpNew);

        }

        //if(!setIdProd.isEmpty()){
        //    prod2cycle = [SELECT Id,ProductCode,Z_Squadra__c,Z_Squadra__r.Name,Z_Squadra__r.ProductCode,Z_Costo_produzione__c,Z_CostoUnitario__c,
        //                    (SELECT Id, UnitPrice,Pricebook2Id FROM PricebookEntries WHERE Pricebook2Id = :off.Z_Listino_ID__c),
        //                    (SELECT Z_PrezzoVariabile__c FROM Estensioni_prezzi_prodotti__r WHERE Z_Listino__c = :off.Z_Listino__c)
        //                    FROM Product2 WHERE Id in :setIdProd];
        //  for(Product2 prod: prod2cycle)
        //      mapProd.put(prod.Id,prod);

        //}

    }
*/
global static void copiaCampiTestataOfferta(Z_Offerta__c offToUpd, Z_Offerta__c selOff){
offToUpd.Z_Trasporto__c=selOff.Z_Trasporto__c;
offToUpd.Z_Tipo__c=selOff.Z_Tipo__c;
offToUpd.Z_TipoImballo__c=selOff.Z_TipoImballo__c;
offToUpd.Z_Tensione_CortoCircuito__c= selOff.Z_Tensione_CortoCircuito__c;
offToUpd.Z_TensioneSecondaria__c= selOff.Z_TensioneSecondaria__c;
offToUpd.Z_TensionePrimaria__c= selOff.Z_TensionePrimaria__c;
offToUpd.Z_TemperaturaAmbiente__c= selOff.Z_TemperaturaAmbiente__c;
offToUpd.Z_StatoApprovazione__c= selOff.Z_StatoApprovazione__c;
offToUpd.Z_Spedizione__c= selOff.Z_Spedizione__c;
offToUpd.Z_Sopralluogo__c= selOff.Z_Sopralluogo__c;
offToUpd.Z_Sistemi__c= selOff.Z_Sistemi__c;
offToUpd.Z_RegolazioniTensione__c= selOff.Z_RegolazioniTensione__c;
offToUpd.Z_Raffreddamento__c= selOff.Z_Raffreddamento__c;
offToUpd.Z_Quantita__c= selOff.Z_Quantita__c;
offToUpd.Z_PotenzaServizioContinuo__c= selOff.Z_PotenzaServizioContinuo__c;
offToUpd.Z_Portata__c= selOff.Z_Portata__c;
offToUpd.Z_PerditeVuoto__c= selOff.Z_PerditeVuoto__c;
offToUpd.Z_PerditeCarico__c= selOff.Z_PerditeCarico__c;
offToUpd.Z_Percentuale__c= selOff.Z_Percentuale__c;
offToUpd.Z_NoteSopralluogo__c= selOff.Z_NoteSopralluogo__c;
offToUpd.Z_NoteCommissioningCliente__c= selOff.Z_NoteCommissioningCliente__c;
offToUpd.Z_NoteCliente__c= selOff.Z_NoteCliente__c;
offToUpd.Z_Neutro__c= selOff.Z_Neutro__c;
offToUpd.Z_NeutroPercentuale__c= selOff.Z_NeutroPercentuale__c;
offToUpd.Z_Terra__c= selOff.Z_Terra__c;
offToUpd.Z_MaterialeConduttori__c= selOff.Z_MaterialeConduttori__c;
offToUpd.Z_MaterialeAvvolgimenti__c= selOff.Z_MaterialeAvvolgimenti__c;
offToUpd.Z_Listino__c= selOff.Z_Listino__c;
offToUpd.Z_Installazione__c= selOff.Z_Installazione__c;
offToUpd.Z_GruppoVettoriale__c= selOff.Z_GruppoVettoriale__c;
offToUpd.Z_GradoProtezioneIP__c= selOff.Z_GradoProtezioneIP__c;
offToUpd.Z_Frequenza__c= selOff.Z_Frequenza__c;
offToUpd.Z_FasePolo__c= selOff.Z_FasePolo__c;
offToUpd.Z_EsecutoreSopralluogo__c= selOff.Z_EsecutoreSopralluogo__c;
offToUpd.Z_CostoTrasporto__c= selOff.Z_CostoTrasporto__c;
offToUpd.Z_CostoImballo__c= selOff.Z_CostoImballo__c;
offToUpd.Z_Commissioning__c= selOff.Z_Commissioning__c;
offToUpd.Z_ClasseIsolamentoSecond__c= selOff.Z_ClasseIsolamentoSecond__c;
offToUpd.Z_ClasseIsolamentoPrimario__c= selOff.Z_ClasseIsolamentoPrimario__c;
offToUpd.Z_CadutaTensione__c= selOff.Z_CadutaTensione__c;
offToUpd.Z_Applicazione__c= selOff.Z_Applicazione__c;
offToUpd.Z_AltitudineInstallazione__c= selOff.Z_AltitudineInstallazione__c;
offToUpd.CurrencyIsoCode= selOff.CurrencyIsoCode;
update offToUpd;
}
/*
    global static void inserisciGruppiRigheOfferta(Z_Offerta__c off, List<CustGrpRighe> listCustGrp,List<Z_Gruppo_offerta__c> listGrpOff){ //, Map<Id,Product2> mapProd

        if(!listGrpOff.isEmpty()){

            //Imposto sul gruppo l'id dell'offerta
            for(Z_Gruppo_offerta__c grpOff:listGrpOff)
                grpOff.Z_Offerta__c = off.Id;

            insert listGrpOff;

            List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();

            //Product2 prd;
            //Scorro le righe per impostare id offerta/gruppo, prezzi e costi
            for(CustGrpRighe currGrpRiga:listCustGrp){
                for(Z_RigaOfferta__c rigaoff: currGrpRiga.listRigheOff){
                    rigaOff.Z_Offerta__c        = off.Id;
                    rigaOff.Z_GruppOfferta__c   = currGrpRiga.grpNew.Id;

                    listRigaOff.add(rigaOff);

                } //for(Z_RigaOfferta__c rigaoff: currGrpRiga.listRigheOff)
            }
            if(!listRigaOff.isEmpty()){
                insert listRigaOff;
                update listRigaOff;
            }

        }

    }

    global static void clearFieldsGrpOffertaAfterClone(Z_Gruppo_offerta__c grpOff){
        grpOff.Z_DaInviare__c = false;
        grpOff.Z_Inviato__c = false;
        grpOff.Z_DataInvio__c = null;
        grpOff.Z_TotaleGGFinale__c = null;
        grpOff.Z_AccessoPost__c = null;
        grpOff.Z_ArrivoCavi__c = null;
        grpOff.Z_FormaSegreg__c = null;
        grpOff.Z_GradoProtezioneIP__c = null;
        grpOff.Z_NumPosizione__c = null;
        grpOff.Z_PosizMorset__c = null;
    }
    public static void clearFieldsRigaOffertaAfterClone(Z_RigaOfferta__c rigaOff){
        rigaOff.Z_GruppOfferta__c = null;
        rigaOff.Z_Offerta__c = null;
        rigaOff.Z_PrezzoCommerciale__c = null;
        rigaOff.Z_ScontoCommerciale__c = null;
        rigaOff.Z_Datarisolutore__c = null;
        rigaOff.Z_elaborazioneRisolutore__c = false;
        rigaOff.Z_ErroreRisolutore__c = null;
    }
    global class CustGrpRighe{
        global Z_Gruppo_offerta__c grpOrig {get; set;}
        global Z_Gruppo_offerta__c grpNew {get; set;}
        global List<Z_RigaOfferta__c> listRigheOff {get; set;}
        global CustGrpRighe(Z_Gruppo_offerta__c grpOrig){
            listRigheOff = new List<Z_RigaOfferta__c>();
            grpNew = grpOrig.clone();
            clearFieldsGrpOffertaAfterClone(grpNew);
            Z_RigaOfferta__c tmpRiga;
            for(Z_RigaOfferta__c rigaOff: grpOrig.Righe_offerta__r){
                tmpRiga = rigaOff.clone(false);
                clearFieldsRigaOffertaAfterClone(tmpRiga);
                listRigheOff.add(tmpRiga);
            }
        }
    }
*/
}