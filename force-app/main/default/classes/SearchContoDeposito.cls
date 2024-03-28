/*
	Autore: Andrea Borsani
	Data creazione: 21/07/2011
	Descrizione: implementa la ricerca degli articoli all'interno del conto deposito
*/
public class SearchContoDeposito {
	
	public String prodInfo						{get; set;}
	public Account cat							{get; set;}
	public List<Z_ContoDeposito__c> listContDep	{get; set;}
	public boolean toRender						{get; set;}
	User catUser;
	public boolean isCat						{get; set;}
	public String  catSelected					{get; set;}
	public String  prodIdSelected				{get; set;}
	Map<Id,Account> mapCat;
	public boolean	showCatColumn				{get; set;}
	
	public String rowCatId						{get; set;}
	
	public SearchContoDeposito(/*ApexPages.StandardController stdCtrl*/)
	{
		prodInfo = null;
		//cat = [select id,Name from Account where id= : stdCtrl.getId()];
		
		catUser = [SELECT Id, AccountId, isPortalEnabled 
				   FROM User 
				   WHERE Id =:UserInfo.getUserId()];
		
		system.debug('$$$ cat '+cat +' - isCat '+isCat);
				   
		if(catUser.AccountId!=null){
			cat = [select id,Name from Account where id= :catUser.AccountId];
			isCat = true;
			
		}
		else
			isCat = false;
		
		system.debug('$$$ cat '+cat +' - isCat '+isCat);
		
		toRender = false;
		showCatColumn = false;
	}
	
	public List<Selectoption> getElencoCat()
	{							  		
		List<Selectoption> options = new List<Selectoption>();
		options.add(new SelectOption('-1','Nessuno'));
		
		List<Account> listCat = new List<Account>([SELECT Id,Name FROM Account 
								 WHERE Z_Macrocategoria__c = :Cost.MACROCAT_CAT AND 
									   Z_Stato_Cliente__c = :Cost.cliAttivo AND isPartner = true
								 ORDER BY Name]);
								 
		mapCat = new Map<Id, Account>();
		for(Account acc : listCat){
			options.add(new SelectOption(acc.Id,acc.Name));
			
			//Popolo la mappa usata per poter invocare la pagina del WS
			mapCat.put(acc.Id, acc);
		} //for(Account acc : listCat)
									 
		return options;
	}
	
	public PageReference findContoDeposito()
    {
        try
        {
        	boolean searchAll = false;
        	
        	showCatColumn  = !isCat && catSelected=='-1';
        	//20/01/2012:ABorsani: rimosso controllo lunghezza codice
            //if(prodInfo!=null && prodInfo!='' && prodInfo.length()>2)
            //{
            
            	//if(prodInfo == null || prodInfo=='')
            	//	searchAll = true;
            system.debug('$$$ catSelected '+catSelected);
            	if((prodInfo == null || prodInfo=='' || prodInfo.length()<5) && showCatColumn){
            			
        			SystemMessage.messageWarning('Specificare almeno cinque caratteri per il nome/codice prodotto');
					toRender = false;
					return null;	
            	}
            
            	if(prodInfo == null || prodInfo=='')
            		searchAll = true;
            	
            	system.debug('$$$ searchAll '+searchAll);
            	
            	//22/02/2012:ABorsani: commentato
            	//if(!isCat && catSelected=='-1'){
            	//	SystemMessage.messageWarning('Specificare un CAT');
				//	toRender = false;
				//	return null;
            	//} //if(!isCat && catSelected=='-1')
            	
                List<List<SObject>> searchList; 
                List<Product2> prodottiFind;
                
                if(!searchAll){
                	
                	//Eseguo una ricerca sul prodotto
                	
                	
                	if(prodInfo.length()>2){
                		
                		searchList = [FIND :prodInfo IN ALL FIELDS RETURNING Product2 (productCode, name, id)];
                		prodottiFind = (List<Product2>)searchList[0];
                	} //if(prodInfo.length()>2)
                	else{
                		
                		ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.WARNING, 'Specificare almeno tre caratteri per il nome/codice prodotto'));
          				toRender = false;
          				return null;
                	}
                } //if(!searchAll)
                
                //List<Product2> listProdFound = 
                //			new List<Product2>(
                //								[Select Id,ProductCode,Name
                //								 From Product2 p
	            //                     			//Seleziono i prodotti dalle righe listino 
	            //                     			//1) Associate ai listini RR
	            //                     			//2) La riga listino deve essere attiva
	            //                     			//3) Il prodotto deve essere un articolo e attivo 
                //                     			Where Id IN (Select Product2Id From PricebookEntry 
                //                     						 Where (Pricebook2.Name like :Cost.LISTINO_RR+'%' and Pricebook2.IsActive=true) 
                //                     						 //Where ((Pricebook2.Name like :cat.Name) and Pricebook2.IsActive=true)
                //                     						         and IsActive=true and Product2.RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and Product2.IsActive=true 
                //                     						         and Product2.Id IN :prodottiFind)
                //                     			Order by Name limit 900]);
                       		
	            if(searchAll || !prodottiFind.isEmpty() ) 
	            {
	            	
	            	   //for(Product2 p: listProdFound)
	            	   //	 system.debug('$$$  '+p);
		
					String catId = isCat ? cat.Id : null;
					String query = 'Select Z_Prodotto__r.ProductCode, Z_Prodotto__r.Name, Z_Prodotto__c, '+
		                		   '	  Z_Disponibilita__c,Z_Quantita__c,Z_Impegnato__c, Z_Cat__c '+ 
		                		   (showCatColumn?',Z_Cat__r.Name ' : '' )+
						           '     From Z_ContoDeposito__c ';
						           //'     Where z_Cat__c = '+ (isCat ? ':catId ':' :catSelected ')  + 
								   //	(searchAll? '' : 'and Z_Prodotto__c in :prodottiFind')
								   
					boolean isFirst = true;
					String catClause = null;
					if(!isCat && catSelected=='-1')
						catClause = null;
					else
						if(!isCat && catSelected!='-1'){
							catClause = ' z_Cat__c = :catSelected ';
							isFirst = false;
						}
					else
						if(isCat){
							catClause = ' z_Cat__c = :catId ';
							isFirst = false;
						}
							
					String prodClause = (searchAll? null : (!isFirst?' AND ' :'' )+ ' Z_Prodotto__c in :prodottiFind');
					
					query += ' WHERE '+ (catClause!=null? catClause : '') + 
								+ (prodClause!=null? prodClause: '')+
							 '     Order by '+ (showCatColumn?' Z_Cat__r.Name,':'')+' Z_Prodotto__r.ProductCode';
					
					system.debug('$$$ query '+query);
					system.debug('$$$ cat '+cat);
					listContDep = Database.query(query);
						
						/* 20/01/2012:ABorsani: commentata versione precedente
						if(isCat)	
		            	   listContDep = [Select Z_Prodotto__r.ProductCode, Z_Prodotto__r.Name, Z_Prodotto__c, 
		                					  Z_Disponibilita__c,Z_Quantita__c,Z_Impegnato__c 
						                From Z_ContoDeposito__c 
						                Where z_Cat__c = :cat.Id and Z_Prodotto__c in :prodottiFind
						                Order by Z_Prodotto__r.ProductCode];
						else{
						
							system.debug('$$$ catSelected '+catSelected);
							
							 listContDep = [Select Z_Prodotto__r.ProductCode, Z_Prodotto__r.Name, Z_Prodotto__c, 
		                					  Z_Disponibilita__c,Z_Quantita__c,Z_Impegnato__c 
							                From Z_ContoDeposito__c 
							                Where z_Cat__c = :catSelected and Z_Prodotto__c in :prodottiFind
							                Order by Z_Prodotto__r.ProductCode];
						}
						*/
					
					 
				   	               
					    
				   if(listContDep.isEmpty())
				   {
				   		ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.WARNING, 'Conto deposito NON disponibile'));
				   		toRender = false;
				   }
				   else{
				   	integer size = listContDep.size();
				   	if(size>1000)
				   		SystemMessage.messageWarning('Causa numerosità prodotti a conto deposito, sono mostrati solo i primi 1000 prodotti');
				   	
				   	integer k=0;
				   	for(integer i=size-1;(size-k)>1000;i--){
				   		
				   		k++;
				   		listContDep.remove(i);
				   	}
				   	
				   	toRender = true;
				   }
	            } //if(!prodottiFind.isEmpty())
				else
				{
					ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.WARNING, 'Nessun prodotto trovato'));
					toRender = false;
				}
                
           // } //if(prodInfo!=null && prodInfo!='' && prodInfo.length()>2)
           // else
           // {
           // 	ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.WARNING, 'Specificare almeno tre caratteri per il nome/codice prodotto'));
           // 	toRender = false;
           // }
               
        return null;    
        }catch(Exception e){
        	return SystemMessage.controllerError('SearchContoDeposito', e);
        }
    }
    
	//Invoca il web service che verifica i movimenti a magazzino
	public PageReference callWS(){
		
		return new PageReference('/apex/DisplayMovimenti?param='+
								(cat!=null? ''+cat.Id : ''+ (showCatColumn? rowCatId: mapCat.get(catSelected).Id))
								+'&art='+prodIdSelected);

	}
	
	public PageReference cancel()
	{
		return new PageReference('/'+cat.Id);
	}
}