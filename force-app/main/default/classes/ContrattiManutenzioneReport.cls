/* Alberto: 11.04.2013
 * Classe per la ricerca dei Contratti in base alle Date di Manutenzione */
public class ContrattiManutenzioneReport {
    
    public Boolean          rendered {get;set;}
    public String           titolo {get;set;}
    public String           sottoTitolo {get;set;}
    public List<Contract>   listContract {get;set;}
    
    public ContrattiManutenzioneReport () {
    
        titolo = 'Contratti in manutenzione';
        sottoTitolo = 'Elenco dei Contratti Attivati che sono in Manutenzione nei prossimi 3 mesi.';
        List<Profile> pList = [Select Id
        						From Profile
        						Where Name IN ('Z_CAT_RESPONSABILE_UPS','Z_STC_ADM','Z_CRM', 'Z_DCI_MSE', :Cost.Profile_Name_Amm)];
        						
        List<User> currUserList = [Select name
        							from User
        							where id=:UserInfo.getUserId() and
        									ProfileId IN :pList];
        									
        if(currUserList.IsEmpty()){
        	
            rendered = true;      
            SystemMessage.messageWarning('Non avete i privilegi per visualizzare questa report.');
        } else {
        	
            rendered = true;
            Date dtToday = date.Today();
            Date dt = dtToday.addDays(90);
            
            listContract = new List<Contract>();
            for(Contract c : [Select Id, Name, Status, OwnerId, StartDate, Z_Data_Scadenza__c, Z_Intervallo_di_Allert__c,
						                          AccountId, Z_Impianto__c, Z_Impianto__r.Name, Z_CAP_Impianto__c, Z_Localita_Impianto__c, Z_Provincia_Impianto__c,
						                          Z_Led_Scadenza__c, Z_Data_Invio_Avviso_Scadenza__c, Z_Tipologia__c, Z_Data_Prima_Manutenzione__c, 
						                          Z_Data_Seconda_Manutenzione__c, Z_Alert_prima_Manutenzione__c, Z_Alert_seconda_Manutenzione__c,
						                          Z_Led_Prima_Manutenzione__c , Z_Led_Seconda_Manutenzione__c, ContractNumber,
						                          Z_Num_Intervento_I_Manut__c, Z_Num_Intervento_II_Manut__c
				                          From Contract 
				                          Where Status = :Cost.CONTRACT_STATUS_ATTIVATO and
				                          		((Z_Data_Prima_Manutenzione__c >=:dtToday and Z_Data_Prima_Manutenzione__c <=:dt) or
				                          		 (Z_Data_Seconda_Manutenzione__c >=:dtToday and Z_Data_Seconda_Manutenzione__c <=:dt)
				                          		 )
				                          Order By Z_Data_Scadenza__c, Name])
                // Visualizzo solo i Contratti Attivati che hanno le Date di Manutenzione a meno di 3 mesi
                // e successive ad oggi
                //if(c.Status == Cost.CONTRACT_STATUS_ATTIVATO) {
                //    if((c.Z_Data_Prima_Manutenzione__c <= dt && c.Z_Data_Prima_Manutenzione__c >= dtToday) || 
                //       (c.Z_Data_Seconda_Manutenzione__c <= dt && c.Z_Data_Seconda_Manutenzione__c >= dtToday))
						listContract.add(c);
                //}
        }
    }
    
}