/**
*			Autore:		Andrea Borsani
*	Data creazione:		12/01/2012
*		  Modifica:		-
*	   Descrizione:		Permette di compilare la fattura CC generata
*						dalla pagina di cerazione
*
**/
public class FatturaCCEditor {

	public boolean 			isLocked	{get; set;}
	public boolean			error		{get; set;}
	public Z_FatturaCC__c	fattCC		{get; set;}
	Z_FatturaCC__c  		tmpFattCC	{get; set;}
	String fattId;
	
	public List<CustFattCCRigaDTL> listCustRigaFatt	{get; set;}
	
	List<Z_Riga_FatturaCC_DTL__c> listRigaDtl;
	List<CustCasoCosto> listCustCasoCosto;
	
	public FatturaCCEditor(ApexPages.StandardController stdCtrl){
		
		try{
			fattId = stdCtrl.getId();
			
			error = false;
			listCustRigaFatt = new List<CustFattCCRigaDTL>();
			listRigaDtl = new List<Z_Riga_FatturaCC_DTL__c>();
			listCustCasoCosto = new List<CustCasoCosto>();
			
			system.debug('$$$ fattId '+fattId);
			checkStato();
			
			fattCC = tmpFattCC.clone(true);
			
			loadRighe();
			
		}catch(Exception e){
			SystemMessage.controllerError('FatturaCCEditor', e);
			
			isLocked = true;
		}
		
	}
	
	Z_FatturaCC__c loadFattura(){
		
		//08/01/2018:ABorsani:sostituito campo Z_Penale__c e aggiunto campi Z_ImportoPenale__c
    	//						Z_ImportoBonus__c, Z_NotaPenale__c, Z_NotaBonus__c
    	//						CRM-935:Modifiche fatturazione
		return [select id, Z_Stato__c, Z_Totale__c, Z_TotaleFattura__c,
							Z_ImportoPenale__c, Z_ImportoBonus__c, Z_NotaPenale__c,
							Z_NotaBonus__c
      				from Z_FatturaCC__c 
      				where id= :fattId];
	}
	
	//Verifica lo stato dell'ordine
    boolean checkStato(){
    			
		tmpFattCC = loadFattura();
      				
      	isLocked = tmpFattCC.Z_Stato__c <> Cost.FattCC_STAGE_APERTO;
    
		if(isLocked)
			SystemMessage.messageWarning('E\' possibile salvare quando lo stato della fattura CC corrisponde a ['+
		                           Cost.FattCC_STAGE_APERTO +']');
	                                 
      	return !isLocked;
	}
    
    public void loadRighe(){
    	
    	//Recupero l'elenco delle righe fattura e dei relativi dettagli 
			List<Z_Riga_FatturaCC__c> listRigaFatt =
							[Select Z_Totale__c, Z_FatturaCC__c, Name,
								(Select Id, Name, Z_Riga_FatturaCC__c, Z_Qta__c, Z_Tariffa__c, 
										Z_Totale__c, Z_Riga_FatturaCC__r.Name
									 From Righe_FatturaCC_DTL__r
								 Order by Name) 
							From Z_Riga_FatturaCC__c
							Where Z_FatturaCC__c= :fattId
							Order by Name];
			
			Map<String,Map<String,Z_Caso_Costi__c>> mapCasoCosto_Descr = 
												new Map<String,Map<String,Z_Caso_Costi__c>>();
			
			//Recupero l'elenco delle voci di costo del CC per determniare successivamente
			//i dettagli modificabili
			Map<String,Z_Caso_Costi__c> tmpMapDescrCaso;
			for(Z_Caso_Costi__c casoCosto: [SELECT Z_CostoTicket_Descrizione__c,Z_InsQta__c,Z_InsTotale__c,Z_TipoTariffa__c 
										   FROM Z_Caso_Costi__c
										   WHERE Z_InsQta__c=: Cost.InsertManuale or Z_InsTotale__c= :Cost.InsertManuale
										   ORDER BY Z_TipoTariffa__c,Z_CostoTicket_Descrizione__c])
				
				if(!mapCasoCosto_Descr.containsKey(casoCosto.Z_TipoTariffa__c))
					
					mapCasoCosto_Descr.put(casoCosto.Z_TipoTariffa__c,
													new Map<String,Z_Caso_Costi__c>{casoCosto.Z_CostoTicket_Descrizione__c=> casoCosto});
					
				else
					mapCasoCosto_Descr.get(casoCosto.Z_TipoTariffa__c).put(casoCosto.Z_CostoTicket_Descrizione__c, casoCosto);
			
			listCustRigaFatt.clear();
			listRigaDtl.clear();
			listCustCasoCosto.clear();
			
			if(!listRigaFatt.isEmpty()){
				
				List<Z_Riga_FatturaCC_DTL__c> tmplistRigaDtl; 
				CustFattCCRigaDTL tmpCustRiga;
				String tmpNomeDTL;
				Z_Caso_Costi__c tmpCasoCosto;
				boolean editQty;
				boolean editTot;
				listRigaDtl = new List<Z_Riga_FatturaCC_DTL__c>();
				
				for(Z_Riga_FatturaCC__c riga: listRigaFatt){
					
					listCustRigaFatt.add(new CustFattCCRigaDTL(riga,null, editQty, editTot));
					
					tmpListRigaDtl = riga.Righe_FatturaCC_DTL__r;
					
					//Verifico se il dettaglio della macrovoce sia modificabile
					if(!tmpListRigaDtl.isEmpty()){
						for(Z_Riga_FatturaCC_DTL__c rigaDtl: tmpListRigaDtl){
							
							editQty = false;
							editTot = false;
							
							system.debug('$$$ rigaDtl.Z_Riga_FatturaCC__r.Name '+rigaDtl.Z_Riga_FatturaCC__r.Name);
							system.debug('$$$ mapCasoCosto_Descr.containsKey(rigaDtl.Z_Riga_FatturaCC__r.Name) '+mapCasoCosto_Descr.containsKey(rigaDtl.Z_Riga_FatturaCC__r.Name));
							
							//Verifico l'esistenza della macrovoce fra quelle modificabili
							if(!mapCasoCosto_Descr.containsKey(rigaDtl.Z_Riga_FatturaCC__r.Name))
								listCustRigaFatt.add(new CustFattCCRigaDTL(null,rigaDtl,editQty,editTot));
							else{
								//La macrovoce possiede delle voci modificabili
								
								tmpNomeDTL = rigaDtl.Name.replace(Cost.TktTariffa_Internet,'').replace(Cost.TktTariffa_Telefonico,'');
								tmpMapDescrCaso = mapCasoCosto_Descr.get(rigaDtl.Z_Riga_FatturaCC__r.Name);
								
								system.debug('$$$ tmpNomeDTL '+tmpNomeDTL+' - tmpMapDescrCaso.containsKey(tmpNomeDTL) '+tmpMapDescrCaso.containsKey(tmpNomeDTL));
								
								//Verifico se la voce sia modificabile
								if(!tmpMapDescrCaso.containsKey(tmpNomeDTL))
									listCustRigaFatt.add(new CustFattCCRigaDTL(null,rigaDtl,editQty,editTot));
								else{
									//La voce risulta modificabile
									
									tmpCasoCosto = tmpMapDescrCaso.get(tmpNomeDTL);
									
									//Verifico quale campo sia modificabile fra la quantita e il totale
									editQty = tmpCasoCosto.Z_InsQta__c == Cost.InsertManuale? true : false;
									editTot	= tmpCasoCosto.Z_InsTotale__c == Cost.InsertManuale? true : false;
									
									system.debug('$$$ editQty '+editQty+' - editTot '+editTot);
									
									if(editQty || editTot)
										listCustCasoCosto.add(new CustCasoCosto(rigaDtl,editQty,editTot));
										//listRigaDtl.add(rigaDtl);
									
									listCustRigaFatt.add(new CustFattCCRigaDTL(null,rigaDtl,editQty,editTot));
								} //else di if(!tmpMapDescrCaso.containsKey(tmpNomeDTL))
							} //if(!mapCasoCosto_Descr.containsKey(rigaDtl.Z_Riga_FatturaCC__r.Name))
						} //for(Z_Riga_FatturaCC_DTL__c rigaDtl: tmpListRigaDtl)
						
						//Riga vuota
						listCustRigaFatt.add(new CustFattCCRigaDTL(null,null,false,false));
					} //if(!tmpListRigaDtl.isEmpty())

				} //for(Z_Riga_FatturaCC__c riga: listRigaFatt)
				
			} //if(!listRigaFatt.isEmpty())
			else{
				isLocked = true;
				SystemMessage.messageError('Nessuna riga di fattura CC presente');
			}
    	
    }
    
	public PageReference Save(){
	
		if(checkStato())
			SaveAll();
	
		return new PageReference('/'+fattCC.Id);	
	}
	
	public void QuickSave(){
	
		if(checkStato())
			SaveAll();
				
	}
	
	void SaveAll(){
		
		Savepoint sp; 
		try{
			
			Z_FatturaCC__c tmpFattCC = [select id
										from Z_FatturaCC__c
										where id=:fattCC.Id
										for update];
			
			sp = Database.setSavepoint();
			
			system.debug('$$$ fattCC '+fattCC);
			
			//08/01/2018:ABorsani:CRM-935:Modifica fatturazione
			//aggiornamento nuovi campi penale e bonus
			update new Z_FatturaCC__c(id = fattCC.Id,
										Z_ImportoPenale__c	= fattCC.Z_ImportoPenale__c,
										Z_ImportoBonus__c	= fattCC.Z_ImportoBonus__c,
										Z_NotaPenale__c		= fattCC.Z_NotaPenale__c,
										Z_NotaBonus__c		= fattCC.Z_NotaBonus__c
										//Z_Penale__c = fattCC.Z_Penale__c
										);
			
			if(!listCustCasoCosto.isEmpty()){
				
				//Calcolo il totale
				Decimal value;
				for(CustCasoCosto ccc: listCustCasoCosto){
					
					if(!ccc.editQta){
						value = ccc.rigaFattDTL.Z_Totale__c;
						if(value.scale()>2)
							value = value.setScale(2);
						
						ccc.rigaFattDTL.Z_Totale__c = value;
					}else{
						
						value = ccc.rigaFattDTL.Z_Qta__c;
						if(value.scale()>0)
							value = value.setScale(0);
						
						ccc.rigaFattDTL.Z_Totale__c = value * ccc.rigaFattDTL.Z_Tariffa__c;
					} //else di if(ccc.editTot==Cost.InsertManuale)
					
					listRigaDtl.add(ccc.rigaFattDTL);
				} //for(CustCasoCosto ccc: listCustCasoCosto)
				
				update listRigaDtl;
			} //if(!listCustCasoCosto.isEmpty())
			
			loadRighe();
			
			//Ricarico la fattura
			fattCC = loadFattura();
				
		}catch(Exception e){
		
			if(sp!=null)
				Database.rollback(sp);
				
			SystemMessage.messageError(e);
		}
		
	}
	
	public PageReference Cancel(){
	
		PageReference pg = new PageReference('/'+fattCC.Id);
		pg.setRedirect(true);
		return pg;	
	}
	
	class CustCasoCosto{
		
		public Z_Riga_FatturaCC_DTL__c rigaFattDTL	{get; set;}
		
		public boolean editQta	{get; set;}
		public boolean editTot	{get; set;}
		
		public CustCasoCosto(Z_Riga_FatturaCC_DTL__c rigaFattDTL, boolean editQta, boolean editTot){
			
			this.rigaFattDTL = rigaFattDTL;
			this.editQta = editQta;
			this.editTot = editTot;
		}
		
	}
	
	class CustFattCCRigaDTL{
		
		public Z_Riga_FatturaCC__c 	rigaFatt	{get; set;}
		
		public Z_Riga_FatturaCC_DTL__c rigaFattDTL	{get; set;}
		
		public boolean editQta	{get; set;}
		public boolean editTot	{get; set;}
		public boolean isEmpty	{get{return rigaFattDTL==null? true : false;}}
		
		public CustFattCCRigaDTL(Z_Riga_FatturaCC__c rigaFatt,
								Z_Riga_FatturaCC_DTL__c rigaFattDTL,
								boolean editQta, boolean editTot){
									
			this.rigaFatt 		= rigaFatt;
			this.rigaFattDTL 	= rigaFattDTL;
			this.editQta		= editQta;
			this.editTot		= editTot;
		}
		
	}
	
}