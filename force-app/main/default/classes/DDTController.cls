/*
*
*	Autore:			Carmine Barbuto
*	Data:			20/07/2011
*	Modifica:		19/09/2011 - ABorsani
*	Descrizione:	Classe per gestire richieste articoli.
*               
*               	1. Visualizzo tutti i moduli non collegati ad un DDT e con stato Approvato
*               	2. Articoli raggruppati per modulo
*               	3. Flag a livello di modulo (o tutti gli articoli o nessuno)
*               	4. Solo articoli con stato Da spedire/Da spedire senza reintegro 
*               	5. Se esistono articoli già collegati, visualizzo il flag alzato
*
*	Classi di test:
*
*/
public class DDTController {
    
    public	List<ModuloGroup>		listModGr	{get; set;}
    public	Map<String,ModuloGroup>	mapG;
    
    public	Z_DDT__c				mainDDT		{get; set;}
    public	Boolean					readOnly	{get; set;}
    
    @testVisible
    static 	String					msgDDT	=	'E\' possibile operare quando lo stato del DDT NON corrisponde a "'+Cost.DDT_STAGE_CHIUSO+'".';
    
    public	DDTController(){
    	
        String ddt = ApexPages.currentPage().getParameters().get('ddt');

        checkStato(ddt);

        //08/11/2011:ABorsani: inserisco gli stati in un set
        Set<String> setStato = new Set<String>{Cost.ArtSost_Stato_DaSpedire, 
        									   Cost.ArtSost_Stato_DaSpedireNoReintegro};
        									   
        //04/04/2012:ABorsani: aggiunto campo Z_Num_Intervento_Man__c
        //15/03/2019:ABorsani: aggiunto filtro per escludere i ricambi anche non hanno lo stato
        //						22013 - ODS gestiti da Primetech
        List<Z_Intervento__c> modList = [SELECT	Id, Name, Z_DDT__c, Z_Num_Intervento_Man__c,
											 (SELECT	Id, Z_Smontato__c, Z_Installato__c, Z_NonReintegrabile__c,
												     	Z_Installato__r.Name, Z_Cod_Installato__c, Z_Quantita__c
											  FROM		Articoli_sostituiti__r
											  WHERE		Z_Stato__c in :setStato AND
											  			isRicambio__c=false) 
        								 FROM	Z_Intervento__c
        								 WHERE	Z_DDT__c = null AND
        								 		Z_Stato__c = :Cost.ModInt_STAGE_APPROVATO AND 
        								 		Z_CAT__c =:mainDDT.Z_CAT__c];
                
        // Creo la struttura raggruppata per modulo
        mapG		=	new	Map<String,ModuloGroup>();
        listModGr	=	new	List<ModuloGroup>();
        
        for (Z_Intervento__c modInt :modList)
        
        	//19/09/2011:ABorsani: verifico che il modulo intervento abbia almeno un articolo
        	// che rispetti le condizioni
        	if(!modInt.Articoli_Sostituiti__r.isEmpty()){
        		
	            ModuloGroup mg = new ModuloGroup();
	            mg.mod = modInt;
	            mg.art = modInt.Articoli_Sostituiti__r;
	            listModGr.add(mg);
	            mapG.put(modInt.Id,mg);
        		
        	}
        
        ModuloGroup tmpMg;
        
        // Verifico la presenza di gruppi di articoli già esistenti
        for (Z_RigaDDT__c rigaDDT :mainDDT.Righe_DDT__r)
            if (mapG.containsKey(rigaDDT.Z_ModuloIntervento__c)) {
            	
            	tmpMg			=	mapG.get(rigaDDT.Z_ModuloIntervento__c);
                tmpMg.isLinked	=	true;
                tmpMg.selected	=	true;
                
                tmpMg.rig.add(rigaDDT);
            }
    }
    
    //Verifica lo stato del DDT
	boolean checkStato(Id ddtID){
	    
	  mainDDT = [SELECT	Id, Name, Z_Stato__c, Z_CAT__c,
	  					(SELECT Id, Z_ModuloIntervento__c
	  					FROM	Righe_DDT__r) 
				FROM	Z_DDT__c
				WHERE	Id =:ddtID];
	    
	  readOnly = (mainDDT.Z_Stato__c == Cost.DDT_STAGE_CHIUSO);
	    
		if(readOnly)
			SystemMessage.messageWarning(msgDDT);
		else
			SystemMessage.messageInfo(msgDDT);
	      
		return !readOnly;
	}
    
    // SALVATAGGIO
    public Pagereference saveAll(){
    	
    	PageReference	retPage;
    	
    	if(checkStato(mainDDT.id)){
    		
	        // Inserisco le righe DDT dei moduli selezionati
	        List<Z_RigaDDT__c> rddt = new List<Z_RigaDDT__c>();
	        List<Z_Intervento__c> mods = new List<Z_Intervento__c>();
	        
	        List<Z_RigaDDT__c> rdel = new List<Z_RigaDDT__c>();
	        
	        for (ModuloGroup modGr : listModGr)
	            if (modGr.selected && !modGr.isLinked){
	            	
	                for (Z_ArticoloSostituito__c a :modGr.mod.Articoli_Sostituiti__r) {
	                		                   	
	                    rddt.add(new Z_RigaDDT__c(	Z_Prodotto__c 			= a.Z_Installato__c,
							                    	Z_Quantita__c 			= a.Z_Quantita__c,
							                    	Z_ModuloIntervento__c 	= modGr.mod.Id,
							                    	Z_NonReintegrabile__c 	= a.Z_NonReintegrabile__c,
							                    	Z_DDT__c 				= mainDDT.Id,
							                    	//18/09/2012:ABorsani:aggiunta mappatura sul campo Z_Articolo__c e il campo univoco
							                    	Z_Articolo__c			= a.Id,
							                    	Z_IdUnivoco__c			= a.Id
							                    	//
							                    )
								);
	                }
	                
	            }else
	            	if (!modGr.selected && modGr.isLinked) {
	            	
	                modGr.mod.Z_DDT__c = null;
	                
	                mods.add(modGr.mod);
	                rdel.addAll(modGr.rig);
	            }   
	        
	        Savepoint sp;
	        try{
	        	sp = Database.setSavepoint();
	        	
		        insert rddt;
		        update mods;
		        
		        // Elimino le righe DDT se un modulo selezionato viene deselezionato
		        delete rdel;
		        //
		        
		        retPage	=	closePage();
		        
	        }catch(Exception e){
	        	
	        	if(sp!=null)
	        		Database.rollback(sp);
	        		
	        	SystemMessage.messageError(''+e);
	        }
    	} //if(checkStato(mainDDT.id))
    	
        return new Pagereference('/'+mainDDT.Id);
    }
    
    // TORNO ALLA PAGINA DEL DDT
    public Pagereference closePage(){
    	
        return new Pagereference('/'+mainDDT.Id);
    }
    
    public class ModuloGroup{
    	
        public	Z_Intervento__c                  mod	{get; set;}
        public	List<Z_ArticoloSostituito__c>    art	{get; set;}
        
        public	List<Z_RigaDDT__c>               rig	{get; set;}
        
        public	Boolean	selected {get; set;}
        public	Boolean	isLinked {get; set;}
        
        public	ModuloGroup() {
        	
            this.selected	= false;
            this.isLinked	= false;
            this.rig		= new List<Z_RigaDDT__c>();
        }
    }
    
}