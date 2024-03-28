/*********************
* Creato da: Ramona
* Data: 30 giugno 2010
* Classi di test: ClonaCasoTest
*********************/

public class ClonaCaso {

    public Case caso_Orig;
    public Boolean viewLink { get; set; }

    public ClonaCaso(ApexPages.StandardController stdController) {
        //Recupero il Caso da clonare
        caso_Orig = [
                Select c.AccountId, c.CaseNumber, c.Description, c.Id, c.Origin,
                        c.Subject, c.Z_Caso_Led__c, c.Z_Caso_Oggetto__c, c.Z_Caso_Rif_Cliente__c,
                        c.Z_Caso_Servizio__c, c.Z_Caso_Sollecito__c, c.Z_Codice_Cliente__c,
                        c.Z_Utente_Finale_Cap__c, c.Z_Utente_Finale_Email__c, c.Z_Utente_Finale_Fax__c,
                        c.Z_Utente_Finale_Indirizzo__c, c.Z_Utente_Finale_Localita__c,
                        c.Z_Utente_Finale_Provincia__c, c.Z_Utente_Finale_RagSoc__c,
                        c.Z_Utente_Finale_Telefono__c,
                        c.Documentazione__c
                from Case c
                Where Case.Id = :ApexPages.currentPage().getParameters().get('id')
        ];
        viewLink = false;
    }
    @AuraEnabled
    public static void updateCase(Id recordId, String selectedValue) {     //UPDATE Documentazione__c WITH THE SELECTED VALUES OF THE MULTIPICKLIST
        Case c = [
                Select Id, Documentazione__c, Z_Gestione_Doc__c
                from Case c
                Where Case.Id = :recordId
        ];

        c.Documentazione__c = selectedValue;
        update c;
    }

    @AuraEnabled
    public static Case getRecord(Id recordId){                              //GETTING ALREADY SELECTED VALUES FROM THE CURRENT RECORD
        return [SELECT Id, Documentazione__c, Z_Caso_Oggetto__c, Z_Caso_Servizio__c FROM Case WHERE Id = :recordId];
    }
    
    @AuraEnabled
    public static Boolean checkProfile(){
        
        ProfiliService__mdt profMdt = [SELECT Id, ProfiliAbilitati__c FROM ProfiliService__mdt WHERE DeveloperName = 'FO'];
        Profile prof = [Select Name from Profile where Id =: UserInfo.getProfileId()];
        
        System.debug('prof.Name: ' + prof.Name);
        if(profMdt != null){
            String profiles = profMdt.ProfiliAbilitati__c;
            System.debug('profiles: ' + profiles);
            if(profiles != null){
                if(profiles.contains(prof.Name)){
                    return true;
                }
            }
        }

        return false;
    }

    @AuraEnabled
    public static void aggiuntaDocumentazioneTecncicaTkt(Case caseOrig, Case caseClone){
        List<Z_Documentazione_Tecnica_Tkt__c> listToInsert = new List<Z_Documentazione_Tecnica_Tkt__c>();
        List<String> codDoc = new List<String>();
        List<Z_DocTecnica__c> listTechnicalDoc = new List<Z_DocTecnica__c>();


        System.debug('caseOrig.Id: ' + caseOrig.Id);
        System.debug('caseOrig.Documentazione__c: ' + caseOrig.Documentazione__c);
        if(String.isNotBlank(caseOrig.Documentazione__c)){
            codDoc = caseOrig.Documentazione__c.split(';');
        }


        System.debug('ClonaCaso.clonazione() --> ' + codDoc);                   //ADDING TO THE CLONED CASE THE RELATED Z_Documentazione_Tecnica_Tkt__c
        if(!codDoc.isEmpty()){
            listTechnicalDoc = [SELECT Id, Z_DocTecnica_Descrizione__c FROM Z_DocTecnica__c WHERE Name IN :codDoc];
        }
        
        List<Z_Documentazione_Tecnica_Tkt__c> docTecnicaExist = [SELECT Id, Z_DocTecnicaTkt_CodDoc__c FROM Z_Documentazione_Tecnica_Tkt__c WHERE Z_Caso_DocTecTkt__c =: caseOrig.Id];
        Set<Id> docTecnicaIds = new Set<Id>();
        for(Z_Documentazione_Tecnica_Tkt__c doc : docTecnicaExist){
            docTecnicaIds.add(doc.Z_DocTecnicaTkt_CodDoc__c);
        }
        
        for (Z_DocTecnica__c cod : listTechnicalDoc) {
            if(!docTecnicaIds.contains(cod.Id)){
                Z_Documentazione_Tecnica_Tkt__c dtt = new Z_Documentazione_Tecnica_Tkt__c(
                        Z_DocTecnicaTkt_CodDoc__c = cod.Id,
                        Z_Caso_DocTecTkt__c = caseClone.Id,
                        Z_DocTecnicaTkt_Descrizione__c = cod.Z_DocTecnica_Descrizione__c,
                        Z_DocTecnicaTkt_Quantita__c = 1
                );
                listToInsert.add(dtt);
            }
        }
        if(!listToInsert.isEmpty()){insert listToInsert;}
    }

    /** Usato dalla action aggiungi documentazione **/
    @AuraEnabled
    public static void saveOggettoCase(Id caseId, String oggetto) {

        Case c = new Case(Id = caseId);
        c.Z_Caso_Oggetto__c = oggetto;
        update c;
    }

    /*  @AuraEnabled
      public static List<String> getPickListValuesIntoList() {
          List<String> plValues = new List<String>();

          Schema.SObjectType objType = Schema.getGlobalDescribe().get('Case');
          Schema.DescribeSObjectResult objDescribe = objType.getDescribe();
          Schema.DescribeFieldResult objFieldInfo = objDescribe.fields.getMap().get('Documentazione__c').getDescribe();
          List<Schema.PicklistEntry> picklistvalues = objFieldInfo.getPicklistValues();

          //Add the picklist values to list.
          for(Schema.PicklistEntry plv: picklistvalues) {
              plValues.add(plv.getLabel());
          }
          plValues.sort();
          return plValues;
      } */

    public PageReference clonazione() {
        PageReference page = null;

        Database.error err1;
        Case caso_Clone = new Case();

        try {
            caso_Clone = caso_Orig.clone(false, false);

            //Aggiungo il riferimento al caso originale
            caso_clone.ParentId = caso_Orig.Id;

            if (caso_Orig.Origin != 'Account BT' && caso_Orig.Origin != 'Account Mercato' && caso_Orig.Origin != 'STC FTC-CAT') {
                //system.debug('&&&& caso .OwnerId:   ' + caso.OwnerId);

                caso_Clone.Z_Caso_Servizio__c = 'Info sul Catalogo';
                caso_Clone.Z_Caso_Oggetto__c = 'Doc. Commerciale';

                caso_Clone.Status = 'In Carico';
                system.debug('&&&& caso .Status:   ' + caso_Clone.Status);

                Database.SaveResult result1 = Database.insert(caso_Clone, false);
                /* Z_Documentazione_Tecnica_Tkt__c dtt = new Z_Documentazione_Tecnica_Tkt__c();
                Id dtId = [SELECT Id FROM Z_DocTecnica__c WHERE Name = :caso_Orig.Documentazione__c].Id;
                dtt.Z_Caso_DocTecTkt__c = caso_Clone.Id;
                dtt.Z_DocTecnicaTkt_CodDoc__c = dtId;
                insert dtt; */
                aggiuntaDocumentazioneTecncicaTkt(caso_Orig, caso_Clone); //ADDING TO THE CLONED CASE THE RELATED Z_Documentazione_Tecnica_Tkt__c
                //page = new PageReference('/'+caso_Clone.Id+'/e?retURL=%2F'+caso_Clone.Id);
                page = new PageReference('/' + caso_Clone.Id);
                page.setRedirect(true);

            } else {
                //errore
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'ATTENZIONE!!! Operazione non valida. Il tkt deve avere una Categoria diversa da "Account BT", "Account Mercato" o "STC FTC-CAT"');
                ApexPages.addMessage(m);
                return null;
            }

        } catch (System.DMLException e) {
            if (caso_Clone != null && caso_Clone.Id != null)
                delete(caso_Clone);
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, SystemMessage.getWellFormedMessage(e)));
        }
        viewLink = true;
        return page;
    }

    public PageReference backCaso() {
        PageReference page = new PageReference('/' + caso_Orig.Id);
        system.debug('&&&& caso .page :   ');
        //PageReference page = new PageReference('/500S0000001S1UW');
        system.debug('&&&& caso .page :   ' + page);

        page.setRedirect(true);
        return page;
    }

    /** metodo usato in clonaTicket --> clonazione "standard" di un ticket **/
    @AuraEnabled
    public static Id clonaTicketStd(Id recordId){

        /** In questo caso sarà sempre un case. Predisposto per gestirne n**/
        List<SObject> newCase = cloneHelper.methodClone('Case', new List<Id>{recordId});

        List<Case> caseToInsert = new List<Case>();
        for (SObject cs : newCase) {
            Case cas = (Case) cs;
            cas.Status = 'In carico';
            cas.OwnerId = UserInfo.getUserId();
            cas.Z_Caso_Oggetto__c = null;
            cas.ParentId = recordId;
            cas.Z_Caso_Sollecito__c = false;
            cas.Z_NumTentativi__c = null;
            cas.DurataChiamata__c = null;
            cas.Z_Commenti_Caso__c = false;
            cas.Z_SMSCliNonRep__c = null;
            //cas.Z_Ticket_Chiuso_in_un_giorno__c = '';
            cas.Z_Tariffa_Tkt__c = null;
            cas.Z_Caso_SMSMHClasseA__c = null;
            cas.Z_Caso_Allegati__c = false;
            cas.Z_TktCasella__c = false;
            cas.Z_Riga_FatturaCC_DTL__c = null;
            cas.RiaperturaTicketPortale__c = false;
            
            //Ramona 05/02/2021 - Inseriti con riferimento al Task Jira BICSWT-1081 
            cas.Z_Caso_Soluzione__c = null;
            cas.Articolo__c = null;
            cas.Squadra__c = null;
            cas.Macrofamiglia__c = null;
            cas.Gruppo__c = null;
            cas.Z_Categorizzazione__c = null;
            cas.Z_Tipologia__c = null;
            
            
            caseToInsert.add(cas);
        }

        insert caseToInsert;

        if (!caseToInsert.isEmpty()) {
            return caseToInsert[0].Id;
        }else{
            return null;
        }

    }
}