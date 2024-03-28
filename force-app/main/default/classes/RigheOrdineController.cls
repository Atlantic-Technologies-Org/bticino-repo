/**
*
* Autore:       Carmine Barbuto
* Data:         20/07/2011
* Descrizione:  Classe per l'inserimento facilitato delle righe ordine.
*				I prodotti disponibili variano a seconda della tipologia
*				dell'ordine (definito dal Tipo Record).
*
*				1. Reso da conto: esclusi prodotti con flag NON REINTEGRABILE
*				   true e inclusi nel magazzino CAT con disponibilità > 0	
*				2. Vendita: solo prodotti listino CAT
*				3. Sostituzione anticipata: solo prodotti listino CAT
*  				4. Conto deposito: solo prodotti listino CAT con flag NON
*				   REINTEGRABILE false
*    
**/
public class RigheOrdineController {
	
	public Z_Ordine__c						mainOrder	{get; set;}
	public List<CustomRiga>					prodotti	{get; set;}	
	public User								catUser		{get; set;}	
	public String							toDel		{get; set;}
	
	public String							qsearch		{get; set;}
	
	public List<CustomProd>					results		{get; set;}
	
	public Integer	counter;
	public Utility__c	ut;
	
	public Boolean isVendita		{get; set;}
	public Boolean isReso			{get; set;}
	public Boolean isAnticipata		{get; set;}
	public Boolean isDeposito		{get; set;}
	public boolean  isBlocked		{get; set;}
	
	public RigheOrdineController(){
		
		try{
			counter = 0;
			String oID = Apexpages.currentPage().getParameters().get('ordine');
			ut = Utility__c.getInstance();
			
			checkStato(oID);
			
			catUser = [SELECT Id, AccountId
						FROM User
						WHERE Id =:UserInfo.getUserId()];
			
			prodotti = new List<CustomRiga>();
			CustomRiga r;
			reloadRighe();

			results = new List<CustomProd>();
			
			// SCARICO LA LISTA PRODOTTI IN BASE AL TIPO RECORD DELL'ORDINE
			if (mainOrder.RecordType.DeveloperName == ut.RTVendita__c) {
				
				isVendita = true;
				isAnticipata = false;
				isReso = false;
				isDeposito = false;
			} else if (mainOrder.RecordType.DeveloperName == ut.RTReso__c) {
				
				isVendita = false;
				isAnticipata = false;
				isReso = true;
				isDeposito = false;
			} else if (mainOrder.RecordType.DeveloperName == ut.RTContoDeposito__c) {
				
				isVendita = false;
				isAnticipata = false;
				isReso = false;
				isDeposito = true;
			} else if (mainOrder.RecordType.DeveloperName == ut.RTSostAnticipata__c) {
				
				isVendita = false;
				isAnticipata = true;
				isReso = false;
				isDeposito = false;
			}
		}catch(Exception e){
			
			SystemMessage.MessageError(e);
		}
	}
	
	//Verifica lo stato dell'ordine
	boolean checkStato(Id oID){
	    
	  mainOrder = [SELECT Id, Name, Z_CAT__c, Z_CAT__r.Name, RecordType.DeveloperName, RecordType.Name,Z_Stato__c 
					 FROM Z_Ordine__c
					 WHERE Id =:oID];
	  
	  isBlocked = (mainOrder.Z_Stato__c<>Cost.ORD_STAGE_BOZZA &&
	         mainOrder.Z_Stato__c<>Cost.ORD_STAGE_APERTO &&
	         mainOrder.Z_Stato__c<>Cost.ORD_STAGE_RIFIUTATO)? true : false;
	    
	  String msg = 'E\' possibile operare quando lo stato dell\'ordine corrisponde '+
	                          'a "'+Cost.ORD_STAGE_BOZZA+'","'+Cost.ORD_STAGE_APERTO+'" e "'+Cost.ORD_STAGE_RIFIUTATO+'"';
	  if(isBlocked)
	    SystemMessage.messageWarning(msg);
	  else
	    SystemMessage.messageInfo(msg);
	      
	  return !isBlocked;
	}
	
	//04/06/2012:ABorsani:creato metodo che restituisce l'id del listino RR e AT-638
	List<Pricebook2> RetrievePricebooks(){
		
		return [SELECT Id FROM Pricebook2 
				WHERE (Name like :(Cost.LISTINO_RR+'%') OR
				       Name like :(Cost.LISTINO_AT+'%')) 
				       and isActive=true];
	}
	
	void reloadRighe(){
		
		counter = 0;
		prodotti.clear();
		CustomRiga cr;
		
		//07/02/2017:ABorsani:aggiunto
		Set<Id> setProdId = new Set<Id>();
		List<CustomRiga> listCRNew = new List<CustomRiga>();
		//
		
		//08/06/2012:ABorsani: gestione prodotto smontato
		for(Z_RigaOrdine__c rigaOrd: [select id,Z_Prodotto__c,Z_Ordine__c,Z_Quantita__c,Z_Prodotto__r.ProductCode,
											Z_Smontato__c, Z_Smontato__r.ProductCode, Z_Note__c
									  from Z_RigaOrdine__c
									  where Z_Ordine__c = : mainOrder.Id]){
				
			cr 					= new CustomRiga(); 
			cr.riga 			= rigaOrd;
			cr.key 				= String.valueOf(counter);
			cr.prodCode 		= rigaOrd.Z_Prodotto__r.ProductCode;
			cr.prodCodeSmont 	= rigaOrd.Z_Smontato__r!=null?rigaOrd.Z_Smontato__r.ProductCode:null;
			
			//07/02/2017:ABorsani:added
			setProdId.add(rigaOrd.Z_Prodotto__c);
			//

			prodotti.add(cr);
			counter ++;
		} //for(Z_RigaOrdine__c rigaOrd:
		
		//07/02/2017:ABorsani:aggiunto per estrazione conto deposito solo per i prodotti selezionati
		addContoDeposito(setProdId, prodotti);
		
	}

	//07/02/2017:ABorsani:aggiunto metodo
	public void ricalcDisp(){
		
		try{
			
			Set<Id> setProdId = new Set<Id>();
			List<CustomRiga> listCRNew = new List<CustomRiga>();
			for(CustomRiga cr: prodotti)
				setProdId.add(cr.riga.Z_Prodotto__c);
			
			//Estrazione conto deposito per i prodotti selezionati
			addContoDeposito(setProdId, prodotti);
			
			checkStato(mainOrder.Id);
			
		}catch(Exception e){
			systemMessage.messageError(e);
		}
	}
	
	// CERCO PRODOTTO - FILTRATI IN BASE AL TIPO ORDINE
	public void search(){
		
		List<Product2> searched;
		
		qsearch = qsearch.trim();
		String codeName = '%' + qsearch + '%';
		results = new List<CustomProd>();
		
		if(isVendita || isAnticipata){
			// Ottengo listino CAT relativo all'ordine
			
			List<Pricebook2> listPb = RetrievePricebooks();
			system.debug('$$$ listPb '+listPb);
			
			List<PricebookEntry> pbes = [SELECT Id, Name, Product2Id, Product2.Name, Product2.ProductCode,Product2.Z_NonReintegrabile__c, UnitPrice 
										 FROM PricebookEntry 
										 WHERE Pricebook2Id in :listPb
										 	   AND isActive=true and
										 	  (Product2.Name like :codeName OR Product2.ProductCode like :codeName) 
										       limit 1000];
			addPricebookEntries(pbes);
			
		}else if (isDeposito) {
			// Ottengo listino CAT relativo all'ordine con flag NON REINTEGRABILE false
			//27/01/2012:ABorsani: tolto il filtro sul prodotto Non reintegrabile perché sarà mostrato
			//a video il messaggio che impedisce la selezione
			
			List<Pricebook2> listPb = RetrievePricebooks();
			
			List<PricebookEntry> pbes = [SELECT Id, Name, Product2Id, Product2.Name, Product2.ProductCode,Product2.Z_NonReintegrabile__c, UnitPrice 
										 FROM PricebookEntry 
										 WHERE Pricebook2Id in :listPb 
										 		AND isActive=true and 
										 		//Product2.Z_NonReintegrabile__c = false AND 
										 	   (Product2.Name like :codeName OR Product2.ProductCode like :codeName) limit 1000];
			addPricebookEntries(pbes);
			
		} else if(isReso){
			
			// Lista Id prodotti a deposito
			List<Id> depositoID = new List<Id>();
			for (Z_ContoDeposito__c curr :[SELECT Id, Z_Prodotto__c, Z_Prodotto__r.Name, Z_Prodotto__r.ProductCode, Z_Disponibilita__c 
											FROM Z_ContoDeposito__c
											WHERE Z_CAT__c =: mainOrder.Z_CAT__c AND 
													Z_Disponibilita__c>0])
				depositoID.add(curr.Z_Prodotto__c);
			//
						
			// Ottengo listino CAT relativo all'ordine con flag NON REINTEGRABILE false
			//27/01/2012:ABorsani: tolto il filtro sul prodotto Non reintegrabile perché sarà mostrato
			//a video il messaggio che impedisce la selezione
			Pricebook2 pb = [SELECT Id
							FROM Pricebook2
							WHERE Name like :(Cost.LISTINO_RR+'%') and 
									isActive=true];
									
			List<PricebookEntry> pbes = [SELECT Id, Name, Product2Id, Product2.Name, Product2.ProductCode,Product2.Z_NonReintegrabile__c,UnitPrice 
										 FROM PricebookEntry 
										 WHERE Pricebook2Id =:pb.Id //AND Product2.Z_NonReintegrabile__c = false 
										 		AND Product2Id IN :depositoID AND isActive=true and
										 		(Product2.Name like :codeName OR Product2.ProductCode like :codeName) limit 1000];
			addPricebookEntries(pbes);
			
		}
	}
	
	void addPricebookEntries(List<PricebookEntry> listPbe){
		
		for (PricebookEntry pbe :listPbe) {
			CustomProd cp = new CustomProd();
			cp.pbe = pbe;
			results.add(cp);
		}
	}
	
	// AGGIUNGO PRODOTTI SELEZIONATI
	public void addRighe(){
		
		boolean found;
		//07/02/2017:ABorsani:aggiunto
		Set<Id> setProdId = new Set<Id>();
		List<CustomRiga> listCRNew = new List<CustomRiga>();
		//
		
		for(CustomProd custProd :results){
			
			found = false;
			if(custProd.selected){
				
				//Verifica esistenza prodotto
				
				//19/07/2012:ABorsani: effettuo il controllo dei duplicati
				// solo se il tipo dell'ordine è diverso da "Sostituzione Anticipata"
				// affinché sia possibile definire più un cambio codice sullo stesso
				// prodotto installato
				if(!isAnticipata)
					for(CustomRiga cr: prodotti)
						if(cr.riga.Z_Prodotto__c == custProd.pbe.Product2Id){
							found = true;
							break;
						} //if(cr.riga.Z_Prodotto__c
				
				if(!found){
					found = false;
					
					//07/02/2017:ABorsani:added
					setProdId.add(custProd.pbe.Product2Id);
					//
					
					CustomRiga cr = new CustomRiga();
					cr.prodCode = custProd.pbe.Product2.ProductCode;
					cr.key 		= String.valueOf(counter);
					cr.riga		= new Z_RigaOrdine__c(Z_Prodotto__c 	= custProd.pbe.Product2Id,
														Z_Ordine__c 	= mainOrder.Id,
														Z_Quantita__c 	= 1);
					if(isAnticipata)
						cr.riga.Z_Smontato__c = cr.riga.Z_Prodotto__c;
				
					listCRNew.add(cr);

					prodotti.add(cr);
					counter ++;
				} //if(!found)
			} //if (custProd.selected)
		} //for (CustomProd custProd
		
		//07/02/2017:ABorsani:aggiunto per estrazione conto deposito solo per i prodotti selezionati
		addContoDeposito(setProdId, listCRNew);
	}
	
	//07/02/2017:ABorsani:aggiunto metodo
	void addContoDeposito(Set<Id> setProdId, List<CustomRiga> listCRNew){
		
		//Estrazione conto deposito solo per i prodotti selezionati
		Map<Id, Z_ContoDeposito__c> mapCD = new Map<Id, Z_ContoDeposito__c>();
		mapCD.putAll(Util_ContoDeposito.retrieveContoDep(mainOrder.Z_CAT__c, setProdId));
		
		for(CustomRiga cr: listCRNew){
			
			system.debug('$$$ cr.riga.Z_Prodotto__c '+cr.riga.Z_Prodotto__c+' - catUser.AccountId '+
							catUser.AccountId+' - mapCD.keySet() '+mapCD.keySet());
			if(mapCD.containsKey(cr.riga.Z_Prodotto__c))
				cr.cd = mapCD.get(cr.riga.Z_Prodotto__c);
		}
		//
	}
	
	// RIMUOVO RIGA
	public void deleteRiga(){
		
		Integer i = 0;
		for (CustomRiga curr :prodotti) 
			if (toDel == curr.key)
				break;
			 else 
				i++;
		
		//system.debug('$$$ prodotti '+prodotti+ ' - toDel '+toDel);
		
		Z_RigaOrdine__c tmpRiga;
		try{
			
			tmpRiga = prodotti.remove(i).riga;
			if(tmpRiga.id!=null)
				delete tmpRiga;
				
		}catch(Exception e){
			SystemMessage.MessageError(e);
		}

	}
	
	// SALVO LE RIGHE
	public void saveAll(){
		
		if(checkStato(mainOrder.Id)){

			List<Z_RigaOrdine__c> righe = new List<Z_RigaOrdine__c>();
			//08/06/2012:ABorsani: verifico che se il prodotto installato differisce
			// da quello smontato, blocco la quantità a 1
			boolean isError = false;
			Z_RigaOrdine__c riga;
			
			for(CustomRiga cr:prodotti){
				
				riga = cr.riga;
				if(riga.Z_Smontato__c==null)
					riga.Z_Smontato__c = riga.Z_Prodotto__c;
					
				if(riga.Z_Prodotto__c != riga.Z_Smontato__c && riga.Z_Quantita__c>1){
					riga.Z_Quantita__c.addError('Qualora il prodotto installato differisce '+
												'dallo smontato, la quantità deve essere pari a 1');
					isError = true;
				}
				
				righe.add(cr.riga);
			} //for (CustomRiga cr:prodotti)
				
			if(!isError)
				try {
					
					upsert righe;
					
					reloadRighe();
					
				} catch (exception e) {
					SystemMessage.messageError(e);
				} 
			
		} //if(checkStato(mainOrder.Id))
	}
	
	// RITORNO ALL'ORDINE
	public Pagereference closePage(){
		
		return new Pagereference('/' + mainOrder.Id);
	}
	
	public class CustomProd{
		
		public Boolean 	selected	{get; set;}
		public Boolean  isNotReinteg	{
									 get{return pbe!=null?
									 			pbe.Product2.Z_NonReintegrabile__c:false;} 
									 set;}  
		public PricebookEntry pbe	{get; set;}
		
		public CustomProd(){
			this.selected = false;
		}
	}
	
	public class CustomRiga{
		
		public Z_RigaOrdine__c 	    riga			{get; set;}
		public String				key				{get; set;}
		public String				prodCode		{get; set;}
		public String				prodCodeSmont 	{get; set;}
		
		//25/01/2017:ABorsani:agginunto per CRM-571:Disponibilità Conto deposito su ordine SA
		public Z_ContoDeposito__c			cd		{get; set;}	
				
		public CustomRiga() {
			
		}		
	}
	
}