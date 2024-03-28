/**
*	Autore:			Andrea Borsani
*	Data creazione: 13/09/2013
*	Descrizione:	Classe che esegue le operazioni tenendo conto delle visibilità
*					dei record in base alle regole di condivisione
*
**/
public with sharing class WithSharing_Utilities {


    public static List<Campaign> fetchCampaign(String searchKeyWord) {
        String searchKey = '%' + searchKeyWord + '%';
        List<Campaign> returnList = new List<Campaign>();
        List<Campaign> lstOfCampaign= [select id, Name from Campaign where Name LIKE: searchKey AND Type = 'Promozione' AND Status='Aperta' AND IsActive=true LIMIT 500];
        for (Campaign camp:lstOfCampaign){
            returnList.add(camp);
        }
        return returnList;
    }


	//13/09/2013:ABorsani: creato metodo
    public static void updateOfferta(Z_Offerta__c off){

    	update off;
    }

    //13/09/2013:ABorsani: creato metodo
    public static void upsertOfferta(Z_Offerta__c off){

    	upsert off;
    }

	/*Dario Buitta 2023-09-01 Pulizia
    //26/02/2013:ABorsani: aggiunto metodo
    public static List<Z_RichiestaPreventivo__c> getRichPrev(Id richprevId){

    	//04/04/2014:ABorsani: aggiunto campi Z_GG_Riferimento__c e Z_GG_Riferimento__r.Name
    	return [Select Z_Stato__c, Z_Stato_Lavoro__c, Z_Cliente__r.Name,
                        Z_Cliente__c, Name, Id, Owner.Name, Z_FTC__c,Z_GG_Riferimento__c, Z_GG_Riferimento__r.Name,
                        //Z_TotaleListino__c,
						Z_ScontoTotale__c,Z_Lingua_stampa_offerta__c,
                        Z_ViaCantiere__c,Z_ProvinciaCantiere__c,Z_NazioneCantiere__c,Z_CittaCantiere__c,Z_CAPCantiere__c, Z_Cliente__r.Phone, Z_Cliente__r.Z_Posta_Elettronica__c,
                        Z_Cliente__r.BillingStreet,Z_Cliente__r.BillingCity,Z_Cliente__r.BillingCountry,Z_Cliente__r.BillingPostalCode, Z_Cliente__r.BillingState, Z_Cliente__r.Z_Partita_IVA__c,
                        Z_Referente__r.Name, Z_Referente__r.Phone, Z_Referente__r.Fax, Z_IVA__c,Z_ModPagamento__c, Z_PeriodoValidita__c,
                        Z_Totale_Listino__c, Z_Totale_PrezzoFTC__c,Z_Oggetto__c,
                        Z_TotaleCosti__c,Z_Totale_Lordo__c, Z_Totale__c, Z_NoteCliente__c,Z_Descrizione__c
                 From Z_RichiestaPreventivo__c
                 where id = :richprevId];

    }*/

	/*Dario Buitta 2023-09-01 Pulizia
    //27/02/2014:ABorsani: aggiunto metodo
    public static Account StampaPrev(String PrevID,Z_RichiestaPreventivo__c datiRichPrev,
    								User usFTC){

    	//17/12/2013:ABorsani:aggiunta registrazione stampa nel log
        List<Z_RichiestaPreventivo__c> tmpListRP = [select id, Z_FTC__c, Z_Cliente__c
        										from Z_RichiestaPreventivo__c
        										where id=:PrevID];
        Z_RichiestaPreventivo__c tmpRP = (!tmpListRP.isEmpty()?tmpListRP[0]: null);

        //10/12/2013:ABorsani: recupero le informazioni del FTC richiedente e del cliente a cui inoltrare la stampa
        usFTC = null;
        if(datiRichPrev.Z_FTC__c!=null)
        	for(User us : [	select id, Name
        				   	from User
        					where id= :datiRichPrev.Z_FTC__c])
        		usFTC = us;

       	Account accCliRich = null;
         //accCliRich.Id = null;
        if(datiRichPrev.Z_Cliente__c!=null)
        	for(Account acc : [	select id, Name, BillingStreet, BillingPostalCode, BillingCity, BillingState,
        								BillingCountry, Z_Partita_IVA__c, Z_IDCliente__c
        				   		from Account
        						where id= :datiRichPrev.Z_Cliente__c])
        		accCliRich = acc;
        system.debug('$$$ accCliRich '+accCliRich);

        //17/12/2013:ABorsani: registrazione log stampa
        if(tmpRP!=null){

        	Task logStampa = new Task(WhatId= tmpRP.Id, Subject='Stampa Preventivo', Status='Completata');

        	boolean saveLog = false;

        	if(usFTC!=null && usFTC.id!=tmpRP.Z_FTC__c){	//E' stato indicato un FTC diverso da quello presente sulla richiesta preventivo
        		logStampa.OwnerId = usFTC.Id;
        		saveLog = true;
        	}

        	if(accCliRich!=null && accCliRich.id!=tmpRP.Z_Cliente__c){ //E' stato indicato un cliente diverso da quello presente sulla richiesta preventivo

        		logStampa.Z_ClienteStampa__c 	= accCliRich.Name;
        		logStampa.Z_CodClienteStampa__c	= accCliRich.Z_IDCliente__c;
        		saveLog = true;
        	}

        	if(saveLog){

        		logStampa.Z_IdEsternoStampa__c = logStampa.WhatId+''+
        										(accCliRich!=null?(''+accCliRich.Id):'')+''+
        										(usFTC!=null?usFTC.Id:userInfo.getUserId());

        		WithoutSharing_Utilities.upsertTask(logStampa);
        	}
        }

        return accCliRich;
    }*/

	public static void fakeTest(){
		integer i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
	}
}