global class BS_ClonaDestinazioneController {
	global class DestWr{
        @auraEnabled
        global String idDest{get;set;}
        @auraEnabled
        global String nameDest{get;set;}
        @auraEnabled
        global Boolean bProcessata{get;set;}
        @auraEnabled
        global String ragioneSociale{get;set;}
        @auraEnabled
		global String eSICcodeDir{get;set;}
        @auraEnabled
        global String eSICcodeCentr{get;set;}
		@auraEnabled
		global String nadCode{get;set;}
        @auraEnabled
        global Boolean bSelezionato{get;set;}
    }
    @auraEnabled
    global static List<DestWr> getListDestMerce(Id parameterId){
        List<DestWr> listWr = new List<DestWr>();
		List<Z_Destinazioni_Merce__c> listDest = [SELECT Id,Name,Z_DM_Ragione_Sociale__c,Z_Stato_DestMerce__c,Z_DM_Codice_NAD__c,
                                                  Z_Codice_Cliente_eSIC_Diretto__c,Z_Codice_Cliente_eSIC_Centralizzato__c 
                                                  FROM Z_Destinazioni_Merce__c WHERE Account__c =: parameterId ORDER BY Name DESC];
        for(Z_Destinazioni_Merce__c myDest : listDest){
            DestWr myWr = new DestWr();
            myWr.idDest=myDest.Id;
            myWr.nameDest=myDest.Name;
            myWr.bProcessata=myDest.Z_Stato_DestMerce__c;
            myWr.ragioneSociale=myDest.Z_DM_Ragione_Sociale__c;
            myWr.eSICcodeDir=myDest.Z_Codice_Cliente_eSIC_Diretto__c;
            myWr.eSICcodeCentr=myDest.Z_Codice_Cliente_eSIC_Centralizzato__c;
            myWr.nadCode=myDest.Z_DM_Codice_NAD__c;
            myWr.bSelezionato=false;
            listWr.add(myWr);            
        }
        return listWr;
    }
    @auraEnabled
    global static void clonaDestinazioni(List<String> listId){
        List<Z_Destinazioni_Merce__c> selectedList = new List<Z_Destinazioni_Merce__c>();
        List<Z_Destinazioni_Merce__c> clonedList = new List<Z_Destinazioni_Merce__c>();
        if(!listId.isEmpty()){
            selectedList = [SELECT Account__c,Id,Z_Cds__c,Z_Codice_Cliente_eSIC_Centralizzato__c,Z_Codice_Cliente_eSIC_di_Riferimento__c,
            				Z_Codice_Cliente_eSIC_Diretto__c,Z_Codice_Listino_Estero__c,Z_Codice_Sede_eSic_Centralizzato__c,Z_Codice_Sede_eSic_Diretto__c, 
            				Z_DM_Cap__c,Z_DM_Codice_Fiscale__c,Z_DM_Codice_NAD__c,Z_DM_Delivery_Point__c,Z_DM_Descrizione_Delivery_Point__c,Z_DM_Fax__c,
            				Z_DM_Gestione_Residuo__c,Z_DM_Indirizzo__c,Z_DM_NumeroCivico__c,Z_DM_Localita__c,Z_DM_Nominativo__c,Z_DM_Partita_IVA__c,
            				Z_DM_Provincia__c,Z_DM_Ragione_Sociale__c,Z_DM_TIPO_CLIENTE__c,Z_Operazione_WEA__c,Z_Referente__c,Z_Settimana_scadenza_OM__c 
            			FROM Z_Destinazioni_Merce__c WHERE Id IN :listId ];
        }
        for(Z_Destinazioni_Merce__c mySelected :selectedList){
            Z_Destinazioni_Merce__c clonedDest = mySelected.clone(false,true);
            clonedDest.Z_Stato_DestMerce__c = false;
            clonedList.add(clonedDest);            
        }
        if(!clonedList.isEmpty()){
            insert clonedList;
        }
       
    }
}