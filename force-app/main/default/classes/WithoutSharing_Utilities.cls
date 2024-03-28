/**
* 	Autore:			Emanuele Martini
* 	Data creazione: 21 Dicembre 2009
* 	Descrizione:	Contiene dei metodi senza che ci siano dei controlli sulla condivisione dei record
*
*	Classi di test per copertura: Test_WithoutSharing
*
**/
public without sharing class WithoutSharing_Utilities{
	
    public static Database.SaveResult[] insertArticoliMO(List<Z_Articoli_MO__c> articoliMO){
    	
       return Database.Insert(articoliMO,false);
    }
    
    public static Database.SaveResult insertPreventivoCaricato(Z_Preventivo_caricato__c newPrevCaricato){
    	
    	return Database.Insert(newPrevCaricato);
    }

	/*Dario Buitta 2023-09-05 Pulizia
    //13/11/2012:ABorsani: creato metodo affinché l'operazione avvenga senza il controllo delle regole
    // di condivisione
    public static void AggiornaSquadraTrattativa(List<Z_SquadraRichiestaPreventivo__c> listSRP){
    
		updateRecords(listSRP);
    }*/
    
    //15/05/2013:ABorsani: creato metodo
    public static void updateGruppiOfferta(List<Z_Gruppo_offerta__c> listGrpOff){
    	
		updateRecords(listGrpOff);
    }
    
    //15/05/2013:ABorsani: creato metodo
    public static void updateOfferta(Z_Offerta__c off){
    	
    	update off;
    }
    
    //17/12/2013:ABorsani: creato metodo
    public static void upsertTask(Task ta){
    	
    	upsert ta Task.Fields.Z_IdEsternoStampa__c;
    }
    
    //11/03/2013:Aborsani: creato metodo    
    public static void updateGruppi(List<Z_Gruppo_offerta__c> listGrpOff){
    	
		updateRecords(listGrpOff);
    }

	/*Dario Buitta 2023-09-01 Pulizia
    //21/03/2014:ABorsani: creato metodo
    public static void updateRichPrev(List<Z_RichiestaPreventivo__c> listRichPrev){
    	
    	updateRecords(listRichPrev);
    }*/
    
    //07/10/2014:ABorsani:aggiunto metodo
    public static void updateContentVersion(List<ContentVersion> listCV){
    	
		updateRecords(listCV);
    }
    
    //13/02/2015:ABorsani: aggiunto metodo
	/*Dario Buitta 2023-08-03 Pulizia
    public static List<Z_Budget_Spesa_Region__c> queryBudgetSpesaRegion(List<User> listUser, integer year){
    	
    	return [select	id, Z_Modalita_Recupero__c, Z_Anno__c, Z_TipoTrattativa__c,
						Z_01__c, Z_02__c, Z_03__c, Z_04__c, Z_05__c, Z_06__c, Z_TipoBudget__c,
						Z_07__c, Z_08__c, Z_09__c, Z_10__c, Z_11__c, Z_12__c, OwnerId
		  		from	Z_Budget_Spesa_Region__c
		  		where	OwnerId in :listUser and
		  				Z_Anno__c=:(''+year)];
    }*/
    
    //25/10/2016:ABorsani:aggiunto metodo
    public static void updateRecords(List<SObject> listSObjs){
		
		update listSObjs;
	}
	
	//26/04/2019:ABorsani: spostato per copertura metodi di test
	public static List<Z_ContoDeposito__c> getContoDepositoCAT(Z_Intervento__c interv, Set<Id> setCatProduct){
		
		return [Select	Z_Prodotto__c, Z_Quantita__c, Z_Impegnato__c
           		 From	Z_ContoDeposito__c
           		 Where	Z_CAT__c= :interv.Z_CAT__c and
           		 		Z_Prodotto__c in :setCatProduct 
           		 for update];
	}
	//
	
}