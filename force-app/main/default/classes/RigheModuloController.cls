/**
*
*	Autore:			Carmine Barbuto
*	Data:			04/07/2011
*	Descrizione:	Classe per gestire l'inserimento facilitato dei prodotti
*					installati/sostituiti associati ad un determinato intervento.
*					-------------------------------------------------------------
*					Installato: visualizzare solo prodotti presenti a deposito
*					Sostituito: visualizzare prodotti a sistema (senza filtri)
*
*	Classi di test: Test_DisplayMovimenti
*
**/
public class RigheModuloController {
	
	public	Z_Intervento__c	mainMod		{get; set;}
	public	User			catUser		{get; set;}
	
	public	String			toDel		{get; set;}
	public	String			copyCode	{get; set;}
	public	String			keyLine		{get; set;}
	public	String			ricIdSel	{get; set;}
	
	public	Integer			counter;
	public	String			moduloID;
	public	String			ownerID;
	
	public	boolean 		isBlocked	{get; set;}
	public	CustomArticolo	custArt		{get; set;}
	
	public	List<CustomArticolo>	articoli	{get; set;}
	
	//07/03/2019:ABorsani: aggiunto per 22013 - ODS gestiti da Primetech
	public	List<CustomArticolo>	listRicambi	{get; set;}
	Map<Id, CustomArticolo>			mapRicambi	{get; set;}
	//
	
	public	static	String	paramModId	=	'moduloid';
	public	static	String	paramOwnId	=	'ownerid';
	
	public RigheModuloController(ApexPages.StandardController stdCtrl){
		
		Map<String, String> mapParams = Apexpages.currentPage().getParameters();
		
		try{
			
			moduloId	=	stdCtrl.getId();
			
			/*
			for(String key: mapParams.keySet())
				if(key.toLowerCase()==paramModId)
					moduloID 	= mapParams.get(key);
				else
					if(key.toLowerCase()==paramOwnId)
						ownerID = mapParams.get(key);
			*/
			
			counter = 0;
			checkStato((Id)moduloID);
			
			ownerID	=	mainMod.OwnerId;
			
			//Ottengo i prodotti disponibili per il CAT corrente
			catUser = [SELECT	AccountId
						FROM	User
						WHERE	Id =:ownerID];
			
			// Aggiungo una riga vuota
			articoli	=	new List<CustomArticolo>();
			
			//07/03/2019:ABorsani: gestione ricambi per 22013 - ODS gestiti da Primetech
			listRicambi	=	new	List<CustomArticolo>();
			mapRicambi	=	new Map<Id, CustomArticolo>();
			//
			
			LoadArticoli();
			
			custArt = new CustomArticolo();
			ResetArticolo();
			
		}catch(Exception e){
			SystemMessage.MessageError(e);
		}
	}
	
	public RigheModuloController(){
		
		Map<String, String> mapParams = Apexpages.currentPage().getParameters();
		
		try{
			
			for(String key: mapParams.keySet())
				if(key.toLowerCase()==paramModId)
					moduloID 	= mapParams.get(key);
				else
					if(key.toLowerCase()==paramOwnId)
						ownerID = mapParams.get(key);
			
			counter = 0;
			checkStato((Id)moduloID);
			
			//Ottengo i prodotti disponibili per il CAT corrente
			catUser = [SELECT	AccountId
						FROM	User
						WHERE	Id =:ownerID];
			
			// Aggiungo una riga vuota
			articoli	=	new List<CustomArticolo>();
			
			//07/03/2019:ABorsani: gestione ricambi per 22013 - ODS gestiti da Primetech
			listRicambi	=	new	List<CustomArticolo>();
			mapRicambi	=	new Map<Id, CustomArticolo>();
			//
			
			LoadArticoli();
			
			custArt = new CustomArticolo();
			ResetArticolo();
			
		}catch(Exception e){
			SystemMessage.MessageError(e);
		}
	}
	
	void LoadArticoli(){
		
		counter = 0;
		
		articoli.clear();
		
		//07/03/2019:ABorsani: gestione ricambi per 22013 - ODS gestiti da Primetech
		listRicambi.clear();
		mapRicambi.clear();
		//
		
		Set<Id> setProdId = new Set<Id>();
		
		//07/03/2019:ABorsani: aggiunto campo isRicambio__c per 22013 - ODS gestiti da Primetech
		for(Z_ArticoloSostituito__c artSost: [select	id,Z_Installato__c,Z_Smontato__c,Z_Quantita__c,Z_Stato__c,Z_Installato__r.Name,
														Z_Cod_Smontato__c, Z_Cod_Installato__c,Z_Difettosita__c, isRicambio__c,
														Z_ModuloIntervento__c
											  from		Z_ArticoloSostituito__c
											  where		Z_ModuloIntervento__c=:moduloID]){
			
			//07/03/2019:ABorsani: gestione ricambi per 22013 - ODS gestiti da Primetech
			if(!artSost.isRicambio__c){
			//
				if(artSost.Z_Installato__c!=null)
					setProdId.add(artSost.Z_Installato__c);
											  	
				articoli.add(addArticoli(artSost));
				counter ++;
				
			//07/03/2019:ABorsani: gestione ricambi per 22013 - ODS gestiti da Primetech
			}else{
				
				CustomArticolo newArt	=	new CustomArticolo(); 
				newArt.art				=	artSost;
				newArt.key				=	artSost.Id;
				
				mapRicambi.put(artSost.Id, newArt);
				listRicambi.add(newArt);
			}
			//
		}
		
		Map<Id,Z_ContoDeposito__c> mapContDep = Util_ContoDeposito.retrieveContoDep(catUser.AccountId, setProdId);
		
		for(CustomArticolo custArt: articoli)
			if(mapContDep.containsKey(custArt.art.Z_Installato__c)){
			
				custArt.cd = mapContDep.get(custArt.art.Z_Installato__c);
			}
			
		if(listRicambi.isEmpty())
			SystemMessage.messageInfo('<b>Nessun ricambio disponibile</b>');
	}
	
	public void applicaRicambio(){
		
		system.debug('### RigheModuloController:applicaRicambio - ricIdSel '+ricIdSel);
		
		if(mapRicambi.containsKey(ricIdSel)){
		
			CustomArticolo	tmpCustArt		=	mapRicambi.get(ricIdSel);
		
			custArt							=	new CustomArticolo();
			custArt.isRicambio				=	true;
			Z_ArticoloSostituito__c artSost	=	tmpCustArt.art;
			
			custArt.art						=	artSost.clone(false, true);
			custArt.art.isRicambio__c		=	false;
		}
	}
	
	CustomArticolo addArticoli(Z_ArticoloSostituito__c artSost){
		
		CustomArticolo newArt = new CustomArticolo(); 
		newArt.art = artSost;
		newArt.key = String.valueOf(counter);
		
		return newArt;
	}
	
	@testVisible
	public static String msgStato	=	'E\' possibile operare quando lo stato del modulo intervento corrisponde '+
	                            		'a "'+Cost.ModInt_STAGE_BOZZA+'","'+Cost.ModInt_STAGE_APERTO+'" e "'+
	                            		Cost.ModInt_STAGE_RIFIUTATO+'" e tipo garanzia diverso da "'+Cost.ModInt_NonGaranzia+'"';
	
	//Verifica lo stato dell'ordine
    boolean checkStato(Id moduloID){
    
		mainMod = [SELECT	Id, Z_Stato__c, Z_CAT__c, Z_Garanzia__c, OwnerId
      				FROM	Z_Intervento__c
      				WHERE	Id =:moduloID];
      				
      	isBlocked = ((mainMod.Z_Stato__c<>Cost.ModInt_STAGE_BOZZA &&
             		mainMod.Z_Stato__c<>Cost.ModInt_STAGE_APERTO &&
             		mainMod.Z_Stato__c<>Cost.ModInt_STAGE_RIFIUTATO)||
             		mainMod.Z_Stato__c==Cost.ModInt_NonGaranzia);
    
		if(isBlocked)
        	SystemMessage.messageWarning(msgStato);
		else
        	SystemMessage.messageInfo(msgStato);
      
		return !isBlocked;
    }
	
	// COPIO INSTALLATO SU SOSTITUITO
	public void copyProd(){
		
		custArt.art.Z_Smontato__c = custArt.art.Z_Installato__c;
	}
	
	// ELIMINO LA RIGA SELEZIONATA - IDENTIFICATA DALLA CHIAVE
	public void removeArticoli(){
		
		if(checkStato(mainMod.Id)){
			Integer i = 0;
			for (CustomArticolo curr :articoli) 
				if (toDel == curr.key)
					break;
				 else 
					i++;
			try{	
				delete articoli.remove(i).art;
			}catch(Exception e){
				SystemMessage.MessageError(e);
			}
		} //if(checkStato(mainMod.Id))
	}
	
	public Pagereference closePage(){
		
		return new Pagereference('/' + moduloID);
	}
	
	// CONTROLLO DISPONIBILITA'
	
	//25/01/2017:ABorsani:added param Map<Id, Z_ContoDeposito__c> mapCD
	boolean checkAvail(Map<Id, Z_ContoDeposito__c> mapCD){
		
		boolean isAvailable = true;
		
		Id prodId = custArt.art.Z_Installato__c;
		system.debug('$$$ prodId '+prodId);
		
		if(prodId!=null){
		
			//25/01/2017:ABorsani:aggiunto per estrazione conto depositp solo per i prodotti selezionati in ricerca
			mapCD.putAll(Util_ContoDeposito.retrieveContoDep(catUser.AccountId, new Set<Id>{prodId}));

			if(mapCD.containsKey(prodId) && mapCD.get(prodId).Z_Disponibilita__c>0)
				custArt.isOut = false;	
			else{
				
				isAvailable = false;
				custArt.isOut = true;
			}			
		}
		
		return isAvailable;
	}
	
	//25/01/2017:ABorsani:aggiunto metodo
	public void ricalcDisp(){
		
		try{
			
			loadArticoli();
			checkStato(moduloId);
			
		}catch(Exception e){
			systemMessage.messageError(e);
		}
	}
	
	//SALVATAGGIO SINGOLO ARTICOLO
	public void saveArticolo(){
		
		Z_ArticoloSostituito__c tmpArt = custArt.art;
		system.debug('$$$ tenpArt: '+tmpArt);
		
		if(checkStato(mainMod.Id)){
			
			boolean isAvailable = false;
			
			if(tmpArt.Z_stato__c==cost.ArtSost_Stato_DaTenere)
				 isAvailable = true;
			else{
			
				Map<Id, Z_ContoDeposito__c> mapCD = new Map<Id, Z_ContoDeposito__c>();
				isAvailable = checkAvail(mapCD);
	
			}
			
			boolean error = false;
			
			Set<Id> setProd = new Set<Id>();
			system.debug('$$$ isAvailable '+isAvailable);
			
			if(isAvailable){
				
				if(tmpArt.Z_Installato__c==null){
					tmpArt.Z_Installato__c.addError('Specificare un valore');
					error = true;
				}
				else
					setProd.add(tmpArt.Z_Installato__c);
	
				if(tmpArt.Z_Stato__c==null){
					tmpArt.Z_Stato__c.addError('Specificare un valore');
					error = true;
				}
				
				if(tmpArt.Z_Difettosita__c==null){
					tmpArt.Z_Difettosita__c.addError('Specificare un valore');
					error = true;
				}
				
				if(!error){
					
					try {
						//system.debug('$$$ custArt.art '+custArt.art);
						if(tmpArt.Z_Smontato__c==null)
							tmpArt.Z_Smontato__c = tmpArt.Z_Installato__c;
						
						//08/11/2011:ABorsani: modificata logica campo Z_NonReintegrabile__c
						if(tmpArt.Z_Stato__c == Cost.ArtSost_Stato_DaSpedireNoReintegro)
							tmpArt.Z_NonReintegrabile__c = true;
						else
							tmpArt.Z_NonReintegrabile__c = [select Z_NonReintegrabile__c
															from Product2
															where id= :tmpArt.Z_Installato__c][0].Z_NonReintegrabile__c;
						
						insert custArt.art;
						
						custArt.key = String.valueOf(counter);
						
						LoadArticoli();
						
						
						ResetArticolo();
					
					} catch (DmlException dml) {
						//system.debug('$$$ dml.getMessage() '+dml.getMessage());
						if (!dml.getMessage().contains('FIELD_CUSTOM_VALIDATION_EXCEPTION'))
							SystemMessage.messageWarning(dml.getMessage());
					}
				}
				
			}else
				SystemMessage.messageWarning('L\'articolo installato non risulta disponibile.');
				
		} //if(checkStato(mainMod.Id))
	}
	
	public void ResetArticolo(){
		
		//15/03/2019:ABorsani:aggiunto per 22013 - ODS gestiti da Primetech
		custArt.isRicambio	=	false;
		//
		custArt.art			= new Z_ArticoloSostituito__c(	Z_ModuloIntervento__c	= moduloID,
															Z_Quantita__c			= 1);
		custArt.key = '0';
	}
	
	public class CustomArticolo{
		
		public	Z_ArticoloSostituito__c		art		{get; set;}
		
		public	String 						codice	{get{return (art==null)?null:(art.Z_Installato__c==null?null:
																				   art.Z_Installato__r.ProductCode);
														}
													}
													
		public	String					  	key		{get; set;}
		public	Boolean						isOut	{get; set;}
		
		//25/01/2017:ABorsani:agginunto per CRM-570:Disponibilità Conto deposito su Articoli sostituiti all'interno dell'intervento
		public	Z_ContoDeposito__c			cd		{get; set;}
		//
		
		//15/03/2019:ABorsani:aggiunto per 22013 - ODS gestiti da Primetech
		public	boolean						isRicambio	{get; set;}
		//
		
		public CustomArticolo() {
			
			this.isOut	=	false;
			this.cd		=	new Z_ContoDeposito__c();
			isRicambio	=	false;
		}
		
	}

}