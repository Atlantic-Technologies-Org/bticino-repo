/**
*	Autore:				Andrea Borsani
*	Data creazione:		04/03/2019
*	Descrizione:		Crea le parti di ricambio da utilizzare eventualmente come
*						articolo sostituito
* 
*	Classi di test:		Test_ManageSparePart
*			
**/
public class ManageSparePart {
    
    public	Z_Intervento__c		modInt			{get; set;}
    public	boolean				isBlocked		{get; set;}
    
	public	List<SelectOption>	listRicAvail	{get; set;}
	public	List<SelectOption>	listRicSel		{get; set;}
    
    public	List<CustRic>		listCustRic		{get; set;}
    
    public	Id					ricIdDel		{get; set;}
    
    Map<Id,	CustRic>	mapCustRic, tmpMapCustRic;
    
    Id	modIntId;
    
    @testVisible
    static	String	qtyInvalidMsg	=	'La quantità deve essere positiva';
    
    @testVisible
    static	String	saveRicMsg		=	'Salvataggio ricambi con successo';
    
    @testVisible
    static	String	delRicMsg		=	'Rimozione avvenuta con successo';	
    
    @testVisible
    String	modUPS;
    
    @testVisible
    static	String	missSparePart	=	'Non esistono ricambi per il modello UPS';
    
    public ManageSparePart(ApexPages.StandardController stdCtrl){
    	
    	modIntId	=	stdCtrl.getId();
    	
    	if(modIntId!=null){
    	
    		listRicAvail	=	new	List<SelectOption>();
    		listRicSel		=	new	List<SelectOption>();
    		listCustRic		=	new	List<CustRic>();
    		
    		tmpMapCustRic	=	new Map<Id,	CustRic>();
    		mapCustRic		=	new Map<Id,	CustRic>();
    		
    		checkStato(modIntId);
    		
    		String	modelloUPS		=	modInt.Z_Modello_UPS__c,
    				objName			=	sObjectType.Z_ArticoloSostituito__c.getName(),
    				fieldNameMain	=	Z_ArticoloSostituito__c.ModelloUPS__c.getDescribe().getName(),
    				fieldNameDep	=	Z_ArticoloSostituito__c.CodiceRicambio__c.getDescribe().getName();
    		
    		system.debug('### ManageSparePart - modelloUPS '+modelloUPS);
    		
    		modUPS	=	modelloUPS;
    		
    		//Recupero dipendenze picklist
    		Map<String,List<Util_Picklist.TPicklistEntry>> mapDep = Util_PickList.GetDependentPicklistEntry(objName, fieldNameMain, fieldNameDep);
    		
    		if(mapDep.containsKey(modelloUPS)){
    			
    			for(Util_Picklist.TPicklistEntry tpe: mapDep.get(modelloUPS)){
    				
    				if(String.isNotBlank(tpe.value)){
    					listRicAvail.add(new SelectOption(tpe.value, tpe.label));
    				}
    			}
    			
    		}else{
    			
				SystemMessage.messageWarning(missSparePart);		
    		}
    		
    		loadRicambi();
    	}
    }
    
    void loadRicambi(){
    	
    	listCustRic.clear();
    	mapCustRic.clear();
    	
    	List<Z_ArticoloSostituito__c>	listAs	=	[select	id, isRicambio__c, Z_Installato__c, CodiceRicambio__c, ModelloUPS__c,
    														Z_Installato__r.Id, Z_Installato__r.Name, Z_Installato__r.ProductCode,
    														Z_Quantita__c
    												from	Z_ArticoloSostituito__c
    												where	Z_ModuloIntervento__c	=	:modIntId and
    														isRicambio__c	= true];
    	
    	CustRic tmpCR;
    	
    	for(Z_ArticoloSostituito__c artSost: listAs){
    		
    		tmpCR	=	new CustRic(artSost, artSost.Z_Installato__r);
    		
	    	mapCustRic.put(artSost.Z_Installato__c, tmpCR);
    	}
    	
    	aggiungiRicambiSel();
    	
    	listCustRic.addAll(mapCustRic.values());
    }
    
    boolean checkStato(Id moduloID){
    
		modInt	 = [SELECT	Id, Z_Stato__c, Z_Modello_UPS__c, OwnerId
      				FROM	Z_Intervento__c
      				WHERE	Id =:moduloID];
      				
      	isBlocked = ((modInt.Z_Stato__c<>Cost.ModInt_STAGE_BOZZA &&
             		modInt.Z_Stato__c<>Cost.ModInt_STAGE_APERTO &&
             		modInt.Z_Stato__c<>Cost.ModInt_STAGE_RIFIUTATO)||
             		modInt.Z_Stato__c==Cost.ModInt_NonGaranzia);
    
		if(isBlocked)
        	SystemMessage.messageWarning(RigheModuloController.msgStato);
		else
        	SystemMessage.messageInfo(RigheModuloController.msgStato);
      
		return !isBlocked;
    }
    
    public void preparaRicambi(){
    	
    	if(listRicSel.isEmpty()){
    		
    		SystemMessage.messageWarning('Selezionare un ricambio');
    	}else{
    		
    		listCustRic.clear();
    				
    		aggiungiRicambiSel();
    		
    		listCustRic.addAll(mapCustRic.values());
    	}
    }
    
	void aggiungiRicambiSel(){
    	
    	List<String> listProdCode	=	new List<String>();
    	
		for(SelectOption so: listRicSel){
			
			listProdCode.add(so.getValue());
		}
		
		List<Product2>	listProd	=	[select	id, Name, ProductCode
										from	Product2
										where	productCode in :listProdCode and
												isActive=true];
												
		for(Product2 prod: listProd){
			
			if(!mapCustRic.containsKey(prod.Id)){
			
				mapCustRic.put(prod.Id, new CustRic(new Z_ArticoloSostituito__c(Z_ModuloIntervento__c	=	modIntId,
																				isRicambio__c			=	true,
																				Z_Installato__c			=	prod.Id,
																				CodiceRicambio__c		=	prod.ProductCode,
																				ModelloUPS__c			=	modUPS),
													prod
										));
			}
		}
    	
    }
    
    public void saveRicambi(){
    	
    	try{
    		
    		if(checkStato(modIntId)){
    			
	    		decimal qty;
	    		
	    		List<Z_ArticoloSostituito__c>	listAS2Upsert	=	new List<Z_ArticoloSostituito__c>();
	    		
	    		Z_ArticoloSostituito__c tmpAs;
	    		boolean isMiss	=	false;
	    		
	    		for(CustRic cr: listCustRic){
	    			
	    			tmpAs	=	cr.artSost;
	    			
	    			qty	= tmpAs.Z_Quantita__c;
	    			
	    			if(qty==null || (qty!=null && qty<=0)){
	    				
						tmpAs.Z_Quantita__c.addError(qtyInvalidMsg);
						isMiss	=	true;
	    			}else
	    				listAS2Upsert.add(tmpAs);
	    		}
	    		
	    		if(!isMiss){
	    			
	    			upsert listAS2Upsert;
	    			
	    			SystemMessage.messageConfirm(saveRicMsg);
	    		}
	    		
	    		loadRicambi();
	    		
    		}
    		
    	}catch(Exception e){
    		
    		SystemMessage.messageError(e);
    	}
    }
    
    public void deleteRicambio(){
    	
    	try{
    		
    		system.debug('### ManageSparePart:deleteRicambio - ricIdDel '+ricIdDel);    		
    		if(checkStato(modIntId)){
    			
	    		if(mapCustRic.containsKey(ricIdDel)){
	    			
		    		CustRic	cric	=	mapCustRic.get(ricIdDel);
		    		
		    		if(cric!=null){
			    		Z_ArticoloSostituito__c	artSost	=	cric.artSost;
			    		
			    		if(artSost.id!=null)
			    			delete artSost;
		    		}
		    			
		    		mapCustRic.remove(ricIdDel);
	    		}
	    		
	    		listCustRic.clear();
	    		listCustRic.addAll(mapCustRic.values());
	    		
	    		SystemMessage.messageConfirm(delRicMsg);
    		}
    		
    	}catch(Exception e){
    		    		
    		SystemMessage.messageError(e);
    	}
    }    
    
    public class CustRic{
		
		public	Z_ArticoloSostituito__c		artSost	{get; set;}
		
		public	Product2					prod	{get; set;}
													
		public	String					  	key		{get; set;}
					
		public CustRic(Z_ArticoloSostituito__c	artSost, Product2 prod) {
			
			this.artSost	=	artSost;
			this.prod		=	prod;
		}
		
	}
}