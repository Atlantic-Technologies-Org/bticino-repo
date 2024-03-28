/* Alberto: 16.01.2013
 * Classe per la ricerca dei Contratti in scadenza */
public class ContrattiInScadenzaReport {
    
    public Boolean          rendered {get;set;}
    public String           titolo {get;set;}
    public String           sottoTitolo {get;set;}
    public List<Contract>   listContract {get;set;}
    
    public ContrattiInScadenzaReport () {
    
        titolo = 'Contratti in scadenza';
        sottoTitolo = 'Elenco dei Contratti Attivati che sono in Scadenza nei prossimi 3 mesi.';
        List<Profile> pList = [Select Id
        						From Profile
        						Where Name IN ('Z_CAT_RESPONSABILE_UPS','Z_STC_ADM', 'Z_STC_ADM', 'Z_DCI_MSE', :Cost.Profile_Name_Amm)];
        						
        List<User> currUserList = [Select name
        							from User
        							where id=:UserInfo.getUserId() and
        									ProfileId IN :pList];
        if(currUserList.IsEmpty()){
        	
            rendered = true;      
            SystemMessage.messageWarning('Non avete i privilegi per visualizzare questa report.');
        } else {
        	
            rendered = true;
            Date dtToday = date.Today(), 
            	dt = dtToday.addDays(90);
            	
            listContract = new List<Contract>();
            for(Contract c : [Select Id, Name, Status, OwnerId, StartDate, Z_Data_Scadenza__c, Z_Intervallo_di_Allert__c,
						                          AccountId, Z_Impianto__c, Z_Impianto__r.Name, Z_CAP_Impianto__c, Z_Localita_Impianto__c, Z_Provincia_Impianto__c,
						                          Z_Led_Scadenza__c, Z_Data_Invio_Avviso_Scadenza__c, Z_Tipologia__c, ContractNumber, Z_Trattativa_Rinnovo_Chiusa__c,
						                          Z_Fax_Inviato__c 
	                          From Contract 
	                          //Where Status IN (:Cost.CONTRACT_STATUS_ATTIVATO,:Cost.CONTRACT_STATUS_SCADUTO)
	                          Where ((Status =:Cost.CONTRACT_STATUS_ATTIVATO and
	                          			Z_Data_Scadenza__c >= :dtToday and 
	                          			Z_Data_Scadenza__c <= :dt) or
	                          		 (Status =:Cost.CONTRACT_STATUS_SCADUTO and
	                          		 	Z_Data_Scadenza__c <= :dt and
	                          		 	Z_Trattativa_Rinnovo_Chiusa__c = false)
	                          		)
	                          Order By Z_Data_Scadenza__c, Name]){
                
                // Visualizzo solo i Contratti Attivati che hanno la Data di Scadenza a meno di 3 mesi...
                //if(c.Status == Cost.CONTRACT_STATUS_ATTIVATO) {
                //    if(c.Z_Data_Scadenza__c <= dt && c.Z_Data_Scadenza__c >= dtToday)
                //        listContract.add(c);
                //}
                
                // ...e quelli Scaduti da max 3 mesi o finché viene impostato il Flag di Trattativa di Rinnovo chiusa
                //if(c.Status == Cost.CONTRACT_STATUS_SCADUTO) {
                //    if(c.Z_Data_Scadenza__c <= dt) // < date.Today()
                //        if(!c.Z_Trattativa_Rinnovo_Chiusa__c) {
                //            listContract.add(c);
                //        }
                //}
                listContract.add(c);
                
            }
		}
    }   
}