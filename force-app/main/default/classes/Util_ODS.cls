/**
*	Autore:			Andrea Borsani
*	Data creazione: 11/11/2014
*	Descrizione:	Contiene metodi di utilità per la parte di ODS
*
**/
public class Util_ODS {

	//public static boolean stopWsCodFatt = false;

	//11/11/2014:ABorsani: identifico contratto attivo legato al serial number
    //						ed il suo impianto 
	public static void RecuperaContrattoImpiantoSerialNumber(Set<String> setSerialNumber, List<Z_OrdineServizio__c> listODS){
		
        Map<String, Contract> mapContr = new Map<String, Contract>();
        
        if(!setSerialNumber.isEmpty())  
	        for(Contract contr: [select id, Z_Impianto__c, Z_Serial_Number_UM__c
	        					 from Contract
	        					 where Z_Serial_Number_UM__c in :setSerialNumber 
	        							and Status= :Cost.CONTRACT_STATUS_ATTIVATO])
	        	mapContr.put(contr.Z_Serial_Number_UM__c.toUpperCase(), contr);
	    
        Contract contr;		
    	for(Z_OrdineServizio__c ods: listODS)
    		if(ods.Z_Serial_Number__c!=null && mapContr.containsKey(ods.Z_Serial_Number__c.toUpperCase())){
    			
    			contr = mapContr.get(ods.Z_Serial_Number__c.toUpperCase());
    			ods.Z_Contratto__c 	= contr.Id;
    			ods.Z_Impianto__c 	= contr.Z_Impianto__c;
    		}else{
    			ods.Z_Contratto__c 	= null;
    			ods.Z_Impianto__c 	= null;
    		}
    
	}
	
	//15/04/2015:ABorsani:generazione impianto da ods
	public static void GeneraImpianto(List<Z_OrdineServizio__c> listODS, Map<Id,Account> mapAcc){
		
		List<Asset> listAssetNew = new List<Asset>();
		Set<Id> setAccId = new Set<Id>();
		
		//Estrazione dati cliente richiedente ODS
		if(mapAcc==null){
			for(Z_OrdineServizio__c ods: listODS)
				setAccId.add(ods.Z_Cliente__c);

			System.debug('Util_ODS setAccId:: ' + setAccId);
				
			mapAcc = new Map<Id,Account>([Select Id, Phone, Fax, Z_Posta_Elettronica__c, BillingStreet, 
				                           		BillingCity, BillingCountry, BillingPostalCode, BillingState, 
				                           		Z_Stato_Fatt__c, Z_Macrocategoria_MSE__c, Z_Macrocategoria__c,
				                           		Z_Codice_Fiscale__c
				                           From Account
				                           Where Id in :setAccId]);

			System.debug('Util_ODS mapAcc:: ' + mapAcc);
		}
		
		Account accInstGen = new Account();
		Account accBt = new Account();
		
		//Estrazione installatore generico o proprietario
		for(Account acc : [Select Id, Z_IDCliente__c, Phone, Fax, Z_Posta_Elettronica__c, BillingStreet, 
                           		BillingCity, BillingCountry, BillingPostalCode, BillingState, 
                           		Z_Stato_Fatt__c, Z_Macrocategoria_MSE__c, Z_Macrocategoria__c,
                           		Z_Codice_Fiscale__c
						   From Account 
						   Where Z_IDCliente__c in (:Cost.IDClienteBT,:Cost.CLINONACRM)]){
			
			if(acc.Z_IDCliente__c == Cost.IDClienteBT)
				accBt = acc;
			
			if(acc.Z_IDCliente__c ==Cost.CLINONACRM)
				accInstGen = acc;
		}
						   
		//Generazione impianti
		Account cliFin;
		Asset imp;
		Map<String, List<Asset>> mapNazioneImp = new Map<String, List<Asset>>();
		Map<Id, List<Asset>> mapAccConPrincImp = new Map<Id, List<Asset>>();
		
		Map<Id, Asset> mapOdsAsset 			= new Map<Id, Asset>();
		Map<Id, Z_OrdineServizio__c> mapOds = new Map<Id, Z_OrdineServizio__c>();
		
		for(Z_OrdineServizio__c os: listODS){
			
			cliFin = os.Z_Cliente_Proprietario__c? mapAcc.get(os.Z_Cliente__c) : accInstGen;
			
			imp = new Asset();
			
			mapOdsAsset.put(os.Id,imp);
			mapOds.put(os.Id, os);
			
			// Creo l'Impianto con Installatore generico BT
			//28/07/2015:ABorsani:sostituzione logica
            //imp.AccountId 							= accBt.Id;
            imp.AccountId 							= os.Z_ClienteInstallatore__c? mapAcc.get(os.Z_Cliente__c).Id : accBt.Id;
            imp.Z_Flag_Installatore_Titolare__c 	= false;
            
            //28/07/2015:ABorsani:commentato in quanto in fase di generazione dell'impianto il contratto non esiste
            //imp.Z_Flag_Titolare_Cliente_Finale__c 	= true;
            
            imp.Z_Cliente_Finale__c 				= cliFin.Id;
            /* imp.Z_Tipo_Impianto_Descr__c 			= 'UM - Ups Metasystem'; R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */
            imp.Name 								= 'Imp per Ods '+os.Name; 
            
            // Inserisco i dati del Proprietario
            imp.Z_Ragione_Sociale_Proprietario__c 	= (os.Z_Cliente_Proprietario__c?null:'Cliente Fittizio per Ods');
            
            //28/07/2015:ABorsani: valorizzazione campi proprietario solo in presenza del flag
            if(os.Z_Cliente_Proprietario__c){
            	
	            imp.Z_Indirizzo_Proprietario__c 		= cliFin.BillingStreet;
	            imp.Z_Provincia_Proprietario__c 		= cliFin.BillingState;
	            imp.Z_CAP_Proprietario__c 				= cliFin.BillingPostalCode;
	            imp.Z_Localita_Proprietario__c 			= cliFin.BillingCity;             
	            imp.Z_Telefono_Proprietario__c 			= cliFin.Phone;
	            imp.Z_Email_Proprietario__c 			= cliFin.Z_Posta_Elettronica__c;
	            imp.Z_Codice_Fiscale_Proprietario__c 	= cliFin.Z_Codice_Fiscale__c;
	            imp.Z_Fax_Proprietario__c 				= cliFin.Fax;
            }
            
            if(os.Z_Cliente_Proprietario__c){
            	//Raggruppamento per cliente finale per estrazione massiva contatti principali
            	if(!mapAccConPrincImp.containsKey(imp.Z_Cliente_Finale__c))
            		mapAccConPrincImp.put(imp.Z_Cliente_Finale__c, new List<Asset>{imp});
            	else
            		mapAccConPrincImp.get(imp.Z_Cliente_Finale__c).add(imp);
            }
            
            // Inserisco l'indirizzo dell'impianto con quello del Soggetto presso cui intervenire
            imp.Z_Indirizzo_Impianto__c 	= os.Z_Indirizzo_Intervento__c;
            imp.Z_Localita_Impianto__c 		= os.Z_Localita_Intervento__c;
            imp.Z_CAP_Impianto__c 			= os.Z_Cap_Intervento__c;
            imp.Z_Provincia_Impianto__c 	= os.Z_Provincia_Intervento__c;
                  
            //Raggruppamento nazioni per aggiornamento massivo               
	        if(cliFin.BillingCountry!=null){
	        	
	        	String country = cliFin.BillingCountry.toLowerCase();
	        	
		        if(!mapNazioneImp.containsKey(country))                                   
					mapNazioneImp.put(country,new List<Asset>{imp});
				else
					mapNazioneImp.get(country).add(imp);
			
	        }
			listAssetNew.add(imp);
		}
		
		//Estrazione massiva contatti principali
		if(!mapAccConPrincImp.isEmpty()){
			
			// Se esiste il Nominativo Principale riporto Cognome e Nome
        	for(Contact c : [Select LastName, FirstName, AccountId
        					 From Contact
                             Where AccountId in :mapAccConPrincImp.keySet() and 
                             		Z_Nominativo_Principale__c = true])
                             		
                for(Asset tmpImp: mapAccConPrincImp.get(c.AccountId)){
	                imp.Z_Cognome_Cliente_Finale__c = c.LastName;
	                imp.Z_Nome_Cliente_Finale__c = c.FirstName;
	            }
		}
		
		//Estrazone massiva delle nazioni
		if(!mapNazioneImp.isEmpty()){
			
			List<String> listCodNaz = new List<String>(mapNazioneImp.keySet());
			
			for(Z_Nazione__c naz: [Select Id, Z_Codice__c, Name
								   From Z_Nazione__c
								   Where Z_Codice__c = :listCodNaz])
				for(Asset impNaz: mapNazioneImp.get(naz.Z_Codice__c.toLowerCase()))
					imp.Z_Nazione_Impianto__c = naz.Name;
				
		}
		
		//Inserimento impianti e associazione ai rispettivi ODS
		if(!listAssetNew.isEmpty()){
			insert listAssetNew;
		
			Z_OrdineServizio__c tmpOs;
			for(Id odsId: mapOdsAsset.keySet()){
				
				tmpOs 	= mapOds.get(odsId);
				imp 	= mapOdsAsset.get(odsId);
				
				tmpOs.Z_Impianto__c = Imp.Id;
			}
		}
		
	}
	
	//15/12/2015:ABorsani:creato metodo per estrazione mail ODS
	public static String recuperaEmail(Z_OrdineServizio__c ods){
		
		String destMail;
		
		if(ods.Z_Provenienza__c == Cost.ODS_PROVENIENZA_TKT && ods.Z_IDTicket__c != null) {
			
			//15/12/2015:ABorsani il campo email sarà Contact.Email anzichè Z_Email_UteFin_2__c
			//13/12/2016:ABorsani: CRM-594: utilizzo campo email Z_Email__c al posto di Contact.Email
			List<Case> listTkt = [Select Id, Contact.Z_Email__c	//Contact.Email //Z_Email_UteFin_2__c
			            			From Case
			            			Where Id = :ods.Z_IDTicket__c];
			
            destMail = (!listTkt.isEmpty()? listTkt[0].Contact.Z_Email__c: null);
            			//(!listTkt.isEmpty()? listTkt[0].Contact.Email: null);
        }else
            destMail = ods.Z_Posta_Elettronica_Cliente__c;

		return destMail;
	}
}