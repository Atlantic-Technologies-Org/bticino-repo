/**
*
* Autore:       Carmine Barbuto
* Data:         06/09/2011
* Descrizione:  Classe per gestire la documentazione delle Pre-Fatture.
*               Viene visualizzato l'elenco dei moduli associati alla fattura.
*               ------------------------------------------------------------------ 
*               Al salvataggio:
*
*               - se tutti i flag sono stati selezionati, i moduli passano allo stato
*                 Pre-fattura, e la pre-fattura va in stato Chiuso.
*                 Sarà possibile accedere alla pagina ma senza possibilità di modifica.
*               - altrimenti si visualizza warning e viene impostato lo stato 
*                 Documentazione incompleta sulla pre-fattura. Un WF invierà una mail
*                 al Responsabile CAT.
**/
public class DocumentazioneController {
    
    // LISTE E MAPPE
    public List<CustomMod>                  moduli      {get; set;}
    public List<Z_RigheFatturaCAT__c>       rf          {get; set;} 
    public Map<String,Z_RigheFatturaCAT__c> mapRighe    {get; set;}
    
    // OGGETTI
    public Z_FatturaMensileCAT__c           fattura     {get; set;}
    
    public String pfID;
    
    // BOOLEANI
    public Boolean allCheck     {get; set;}
    public Boolean readOnly     {get; set;}
    
    public static String paramFatt	= 'pfID';
    
    public DocumentazioneController(){
    	
        // INIZIALIZZAZIONI
        moduli = new List<CustomMod>();
        mapRighe = new Map<String,Z_RigheFatturaCAT__c>();
        readOnly = false;
        
        //19/09/2011:ABorsani: vedi commento di sotto
        allCheck = false;
        pfID = ApexPages.currentPage().getParameters().get(paramFatt);
        
        //20/01/2012:ABorsani: aggiunto campo Z_Titolare_CAT__c
        fattura = [SELECT Id, Name, Z_ImportoTotale__c, Z_Spesa__c, Z_Mod_Amministrativi__c, Z_Importo_Inter_Spese__c, 
        				  Z_Periodo__c, Z_Stato__c, Z_Titolare_CAT__c 
                  FROM Z_FatturaMensileCAT__c 
                  WHERE Id =: pfID];
                  
        if (fattura.Z_Stato__c == Cost.FatMensCat_STAGE_Chiuso) 
        	readOnly = true;
         
        rf = [SELECT Id, Z_ModuloIntervento__c, Z_Stato__c, Z_Note__c, Z_SF_Selected__c, Z_Importo_ModAmm__c, Z_Importo_Tot__c, 
        			 Z_TotaleInterventi__c, Z_Spese_Int__c  
              FROM Z_RigheFatturaCAT__c 
              WHERE Z_FatturaMensileCAT__c =: pfID];
        
        // POPOLO MAPPA E LISTA ID MODULI
        List<String> mIDs = new List<String>();
        for (Z_RigheFatturaCAT__c curr : rf) {
            mIDs.add(curr.Z_ModuloIntervento__c);
            mapRighe.put(curr.Z_ModuloIntervento__c,curr);
        }
        
        // OTTENGO I MODULI E COSTRUISCO LA STRUTTURA CUSTOM
        //23/12/2011:ABorsani: rimosso campo RecordType.Name
        List<Z_Intervento__c> listModInt = [SELECT Id, Name, Z_Note_BT__c, Z_Stato__c,  Z_Garanzia__c, Z_Importo__c, 
                                             Z_Spese__c, Z_Num_Intervento_Man__c, Z_Tipo_Intervento__c  
                                      FROM Z_Intervento__c 
                                      WHERE Id IN:mIDs];
                                       
        for (Z_Intervento__c modInt : listModInt) {
            CustomMod temp = new CustomMod();
            temp.modulo = modInt;
            
            if (readOnly) temp.selected = true;
            
            temp.riga = mapRighe.get(modInt.Id);
            
            //19/09/2011:ABorsani: forzo la selezione di tutte le voci poiché, in genere, sono poche
            //                     le eccezioni che prevedano la rimozione del flag
            //23/12/2011:ABorsani: commentata in quanto non più necessaria
            //temp.riga.Z_SF_Selected__c = true;
            
            moduli.add(temp);
        }
        
    }
    
    // METODI GESTIONE MASSIVA FLAG
    public void selectAll(){
    	
        for (CustomMod curr :moduli) {
            curr.riga.Z_SF_Selected__c = true;
            curr.selected = true;
        }
        allCheck = true;
    }
    
    public void deselectAll(){
    	
        for (CustomMod curr :moduli) {
            curr.riga.Z_SF_Selected__c = false;
            curr.selected = false;
        }
        allCheck = false;
    } 
    
    public void checkFlag(){
    	
        // Controllo flag
        allCheck = true;
        for (CustomMod curr : moduli)
            //if (!curr.selected) {
            if (!curr.riga.Z_SF_Selected__c) {
                allCheck = false;
                break;
            }
    }
    
    // SALVATAGGIO
    public Pagereference saveAll(){
    	
    	PageReference retPage;
    	
    	//20/01/2012:ABorsani: gestione transazione
    	Savepoint sp;
    	
    	try{
    		
	        // CASO 1: Fattura in stato incompleta e salvataggio note su righe fattura
	        if (!allCheck) {
	        	
	            fattura.Z_Stato__c = Cost.FatMensCat_STAGE_DocIncompl;
	            List<Z_RigheFatturaCAT__c> rfcat = new List<Z_RigheFatturaCAT__c>();
	            for (CustomMod cm : moduli)
	                rfcat.add(cm.riga);
	    
	        	sp = Database.setSavepoint();
	        	
	            update rfcat;
	            update fattura;  // Si scatena il WF che invia della mail al responsabile CAT
	            
	            //20/01/2012:ABorsani: generazione task al titolare CAT (Z_Titolare_CAT__c)
				Task ta = new Task(	OwnerId 	= fattura.Z_Titolare_CAT__c,
									Description = 'E\' stata richiesta della documentazione per la fattura di '+fattura.Name,
	            					subject 	= 'Documentazione Incompleta fattura '+ fattura.Name,
	            					WhatId 		= fattura.Id);
	            					
	            insert ta;
	            
	        } else {
	        	
	        	// CASO 2: Chiusura fattura e aggiornamento moduli
	            fattura.Z_Stato__c = Cost.FatMensCat_STAGE_Chiuso;
	            
	            List<Z_Intervento__c> mi = new List<Z_Intervento__c>();
	            for (CustomMod cm : moduli) {
	                cm.modulo.Z_Stato__c = Cost.ModInt_STAGE_PreFatturato;
	                mi.add(cm.modulo);
	            }
	            
	        	sp = Database.setSavepoint();
	        	
	            update fattura;
	            update mi;
	        }
	        
	        retPage = new Pagereference('/'+fattura.Id);
        
    	}catch(Exception e){
    		
    		if(sp!=null) 
    			Database.rollback(sp);
 					
			SystemMessage.messageError(e);
    	}
        
        return retPage;
    }
    
    // CHIUSURA PAGINA
    public Pagereference closePage(){
    	
        return new Pagereference('/' + pfID);
    }
    
    // -------------------------------------------------------
    
    // STRUTTURA CUSTOM - Gestione flag e campo nota
    public class CustomMod{
    	
        public Boolean              selected    {get; set;}
        public Z_Intervento__c      modulo      {get; set;}
        public Z_RigheFatturaCAT__c riga        {get; set;}
        
        public CustomMod()
        {
            this.selected = false;
        }
    }
}