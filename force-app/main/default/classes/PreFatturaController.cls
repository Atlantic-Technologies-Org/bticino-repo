/**
*
*	Autore:			Carmine Barbuto
*	Data:			05/07/2011
*	Descrizione:	Classe per gestire la generazione mensile di tutta la struttura
*					Pre-Fatture.
*	Classi di test:	<runTest>TEST_TrattativaHandler</runTest>
*				------------------------------------------------------------------ 
*				Record generati:
*
*				- record Aggregato fatture con nome <mese><anno> e codice numerico
*				  <anno><mese> Esempio: (Maggio 2011) 201105, titolare chi esegue
*				  l'operazione.
*       		- record Fattura CAT per ogni CAT in stato Aperto
*				- record Riga Fattura per ogni Modulo del CAT in stato "Approvato"
*				  e non ancora associato ad una fattura (campo lookup vuoto)
*
**/
public class PreFatturaController {
	
	// LISTE
	Z_AggregatoFattureMensili__c 	mensile;
	List<Z_FatturaMensileCAT__c> 	listFatture 	{get; set;}
	List<Z_RigheFatturaCAT__c>		listRighe		{get; set;}
	
	// MAPPE
	public Map<String,String> 						mapMonth;	// MAPPA INTERO MESE-TESTO MESE
	public Map<String,List<Z_Intervento__c>>		mapCatMod;	// MAPPA ID CAT-LISTA MODULI
	public Map<String,Z_RigheFatturaCAT__c> 		mapRighe;	// MAPPA ID MODULO-RIGA FATTURA
	public List<SelectOption>						listOptYear		{get;set;}
	public List<SelectOption>						listOptMonth	{get;set;}
	public String									yearSelected	{get;set;}
	public String									monthSelected	{get;set;}
	
	DefaultCAT__c defCATCS;
	
	//18/10/2016:ABorsani:aggiunte variabili
	public String 				tipoPrefSel		{get; set;}
	public List<SelectOption> 	listTipoPref	{get; set;}
	public String				noSelTipoPref	= '-1';
	//
	
	public PreFatturaController(ApexPages.StandardController stdCtrl){
		
		listOptYear 	= new List<SelectOption>();
		listOptMonth 	= new List<SelectOption>();
		listTipoPref 	= new List<SelectOption>();
		
		//09/01/2015:ABorsani:aggiunta istruzione
		defCATCS = DefaultCAT__c.getInstance();
		
		//23/12/2011:ABorsani: data di default sul mese precedente
		DateTime dtPrevMonth = DateTime.now().addMonths(-1);
		
		for(integer year = dtPrevMonth.year()-1,i=0;i<20;i++)
			listOptYear.add(new SelectOption(''+(year +i), ''+(year+i)));
			
		yearSelected = ''+dtPrevMonth.year();	
			
		for(integer i=1;i<13;i++)
			listOptMonth.add(new SelectOption((i<10?'0'+i:''+i),(i<10?'0'+i:''+i)));
			
		integer currMonth = dtPrevMonth.month();
		
		monthSelected = (currMonth<10?'0':'') + currMonth;

		mapMonth = generaPicklistMesi();

		//18/10/2016:ABorsani:aggiunte istruzioni
		listTipoPref.add(new SelectOption(noSelTipoPref,'-- Nessuno --'));
		for(Schema.PicklistEntry pe: Z_AggregatoFattureMensili__c.Z_TipoPrefatt__c.getDescribe().getPicklistValues())
			if(pe.isActive())
				listTipoPref.add(new SelectOption(pe.getValue(), pe.getLabel()));
		//
	}

	Map<String, String> generaPicklistMesi() {

		Map<String, String> mapMonth = new Map<String,String>();

		mapMonth.put('01', 'Gennaio');
		mapMonth.put('02', 'Febbraio');
		mapMonth.put('03', 'Marzo');
		mapMonth.put('04', 'Aprile');
		mapMonth.put('05', 'Maggio');
		mapMonth.put('06', 'Giugno');
		mapMonth.put('07', 'Luglio');
		mapMonth.put('08', 'Agosto');
		mapMonth.put('09', 'Settembre');
		mapMonth.put('10', 'Ottobre');
		mapMonth.put('11', 'Novembre');
		mapMonth.put('12', 'Dicembre');

		return mapMonth;
	}
	
	public PageReference generaFatture(){
		
		PageReference retPage;
		
		//18/10/2016:ABorsani:aggiunto controllo
		if(tipoPrefSel!=noSelTipoPref){
		
			Savepoint sp = Database.setSavepoint();
			
			try{
				
					mensile = new Z_AggregatoFattureMensili__c(	Name			= mapMonth.get(monthSelected) + ' ' + yearSelected,
																//09/01/2015:ABorsani:aggiunta gestione UPS
																//12/05/2016 Rotatori - Primetech - Cambiato "Mixnet" in "UPS"
																//18/10/2016:ABorsani:sostituzione logica
																//Z_CodicePeriodo__c = yearSelected + monthSelected + (defCATCS.Z_PrefatturazioneUPS__c?'UPS':''
																Z_CodicePeriodo__c	= yearSelected + monthSelected + tipoPrefSel,
																//

																Z_Anno__c			= yearSelected,
																Z_Mese__c			= monthSelected,

																//18/10/2016:ABorsani:sostituzione logica
																//Z_Tipo__c = (defCATCS.Z_PrefatturazioneUPS__c?'Mixnet':'Altri');
																Z_Tipo__c = tipoPrefSel,
																//

																//18/10/10/2016:ABorsani:aggiunta istruzione
																Z_TipoPrefatt__c= tipoPrefSel
					);

					// Inserisco aggregato mensile
					insert mensile;

					/*11/11/2019:ABorsani:logica spostata nel batch per superare limite 60secondi 30811 - Prefatturazione CAT - URGENTE

					// Preparo la struttura
					mapCatMod = new Map<String,List<Z_Intervento__c>>(); // MAPPA ID CAT-LISTA MODULI
					
					// 09/03/2015:SAnastasi: commenatata versione precedente
					//Map<Id,Account> mapCAT = new Map<Id,Account>([SELECT Id FROM Account 
					//					  WHERE Z_Macrocategoria__c = :Cost.MACROCAT_CAT AND 
					//					  		Z_Stato_Cliente__c = :Cost.cliAttivo AND isPartner = true]);
					//
					
					//09/03/2015:SAnastasi: le prefatture per UPS sono generate solo per il cat Mixnet
					Map<Id,Account> mapCAT;
	            	
	            	////18/10/2016:ABorsani:commentata logica precedente
	            	////12/05/2016: Rotatori - Sviluppo Primetech - Modifica Query con IN Custom Setting
	            	//set<String> pivaCAT =  new set<String>();
	                //for (Clienti_CAT__c cat_cli : Clienti_CAT__c.getall().values())
					//	pivaCAT.add(cat_cli.Name);
	            	//
					//if (defCATCS.Z_PrefatturazioneUPS__c) {
					//	mapCAT = new Map<Id,Account>([SELECT Id FROM Account
					//					  WHERE Z_Macrocategoria__c = :Cost.MACROCAT_CAT AND Z_Partita_IVA__c IN :pivaCAT  AND
					//					  		Z_Stato_Cliente__c = :Cost.cliAttivo AND isPartner = true]);
					//} else {
					//	mapCAT = new Map<Id,Account>([SELECT Id FROM Account
					//					  WHERE Z_Macrocategoria__c = :Cost.MACROCAT_CAT AND Z_Partita_IVA__c NOT IN :pivaCAT  AND
					//					  		Z_Stato_Cliente__c = :Cost.cliAttivo AND isPartner = true]);
					//}
					//
					
					//18/10/2016:ABorsani:sostituzione logica estrazione account da prefatturare
					mapCAT = new Map<Id,Account>([SELECT Id
													FROM Account 
										 			WHERE Z_Macrocategoria__c 	= :Cost.MACROCAT_CAT AND 
										 					Z_TipoPrefatt__c 	= :tipoPrefSel  AND
										  					Z_Stato_Cliente__c 	= :Cost.cliAttivo AND 
										  					isPartner = true]);
						
					system.debug('$$$ mapCAT.keySet() '+mapCAT.keyset());
					System.debug('MENSILE: ' + mensile);
			
					// Genero le fatture correlate
					fatture = new List<Z_FatturaMensileCAT__c>();
					//for (String curr :mapCatMod.keySet())
					for (ID catId : mapCAT.keySet())
						fatture.add(new Z_FatturaMensileCAT__c(Name = mensile.Name,Z_CAT__c = catId, Z_Periodo__c = mensile.Id));
					
					System.debug('FATTURE: ' + fatture);
					insert fatture;
					
					//23/12/2011:ABorsani: aggiunto controllo selezione moduli creati nel mese specificato
					Date dtMonthStart = Date.newInstance(Integer.valueOf(yearSelected), Integer.valueOf(monthSelected),1); // primo giorno del mese specificato
					Date dtMonthEnd = dtMonthStart.addMonths(1); //Date.newInstance(Integer.valueOf(yearSelected), Integer.valueOf(monthSelected),1); // primo giorno del mese specificato
					//dtMonthEnd	  =  dtMonthEnd.addMonths(1);
					system.debug('$$$ dtMonthStart '+dtMonthStart +' - dtMonthEnd '+dtMonthEnd);
				
					//Recupero l'elenco dei moduli
					
					//23/12/2011:ABorsani: aggiunto campo Z_Tipo_Intervento__c
					//09/01/2015:ABorsani: gestione fatturazione UPS prevede l'estrazione dei soli moduli intervento UPS
					//					   la query diventa in formato testuale
					//List<Z_Intervento__c> moduli = [SELECT Id, Z_CAT__c, Z_Importo__c, Z_Spese__c, Z_Tipo_Intervento__c 
					//								FROM Z_Intervento__c 
					//								WHERE Z_RigaPreFattura__c = null AND Z_Stato__c = :Cost.ModInt_STAGE_APPROVATO
					//									  //AND Z_DataIntervento__c>= :dtMonthStart 
					//									  and Z_DataIntervento__c< :dtMonthEnd 
					//								AND (Z_NumArticoliSped__c = 0 OR (Z_NumArticoliSped__c > 0 AND Z_DDT__c <> null AND Z_DDT__r.Z_Stato__c = :Cost.DDT_STAGE_CHIUSO))];
					//
	
					String modIntApprov = Cost.ModInt_STAGE_APPROVATO;
					String ddtChiuso = Cost.DDT_STAGE_CHIUSO;
					//String tipoUPS = 'UPS';
					
					//18/03/2015:ABorsani:aggiunto filtro CAT
					Set<Id> setCatId = mapCAT.keySet();
					system.debug('$$$ setCatId '+setCatId);
					
					String queryModInt = 'SELECT Id, Z_CAT__c, Z_Importo__c, Z_Spese__c, Z_Tipo_Intervento__c ' +
										 'FROM Z_Intervento__c '+
										 'WHERE Z_RigaPreFattura__c = null AND Z_Stato__c = :modIntApprov '+
										 ' and Z_DataIntervento__c< :dtMonthEnd '+
										 //18/03/2015:ABorsani:la prefatturazione UPS considera tutti i tipi di intervento
										 //(defCATCS.Z_PrefatturazioneUPS__c?'and Z_Tipo_Intervento__c=:tipoUPS ':'')+
										 //18/03/2015:ABorsani:aggiunto filtro CAT
										 ' AND Z_CAT__c in :setCatId'+
										 ' AND (Z_NumArticoliSped__c = 0 OR (Z_NumArticoliSped__c > 0 AND Z_DDT__c <> null AND Z_DDT__r.Z_Stato__c = :ddtChiuso))';
					
					List<Z_Intervento__c> moduli = Database.query(queryModInt);
					
					//Inserisco i moduli in una mappa composta "id CAT"-"elenco moduli"
					for (Z_Intervento__c modInt :moduli)
						if (!mapCatMod.containsKey(modInt.Z_CAT__c))
							mapCatMod.put(modInt.Z_CAT__c,new List<Z_Intervento__c>{modInt});
						else 
							mapCatMod.get(modInt.Z_CAT__c).add(modInt);
						
					// Genero le righe
					righe = new List<Z_RigheFatturaCAT__c>();
					mapRighe = new Map<String,Z_RigheFatturaCAT__c>(); // MAPPA ID MODULO-RIGA FATTURA
					Z_RigheFatturaCAT__c tmpRigaFattCAT;
					
					for(Z_FatturaMensileCAT__c fmCAT :fatture)
						if(mapCatMod.containsKey(fmCAT.Z_CAT__c))
							for (Z_Intervento__c mod : mapCatMod.get(fmCAT.Z_CAT__c)) {
		
								//23/12/2011:ABorsani: aggiunto campo Z_Tipo_Intervento__c
								tmpRigaFattCAT = new Z_RigheFatturaCAT__c(Name 						= mensile.Name,
																			Z_ModuloIntervento__c 	= mod.Id, 
																			Z_TotaleInterventi__c 	= mod.Z_Importo__c,
																			Z_Spesa__c 				= mod.Z_Spese__c,
																			Z_FatturaMensileCAT__c 	= fmCAT.Id,
																			Z_Tipo_Intervento__c 	= mod.Z_Tipo_Intervento__c);
								mapRighe.put(mod.Id,tmpRigaFattCAT);
								righe.add(tmpRigaFattCAT);
							}
					
					insert righe;
					System.debug('RIGHE: ' + righe);
					
					//System.debug('MODULI: ' + moduli);
					//System.debug('MAP RIGHE: ' + mapRighe);
					
					// Aggiorno i moduli intervento legandoli alle righe
					for (Z_Intervento__c interv :moduli)
						if (mapRighe.containsKey(interv.Id))
							interv.Z_RigaPreFattura__c = mapRighe.get(interv.Id).Id;
					
					update moduli;
					*/

					// Preparo la struttura
					mapCatMod = new Map<String,List<Z_Intervento__c>>(); // MAPPA ID CAT-LISTA MODULI

					Map<Id,Account> mapCAT = new Map<Id,Account>([  SELECT  Id
																	FROM    Account
																	WHERE   Z_Macrocategoria__c = :Cost.MACROCAT_CAT AND
																	Z_TipoPrefatt__c 	= :tipoPrefSel  AND
																	Z_Stato_Cliente__c 	= :Cost.cliAttivo AND
																	isPartner = true]);

					system.debug('### mapCAT.keySet() '+mapCAT.keyset());
					System.debug('### PrefatturaController:generaFatture() - mensile ' + mensile);

					// Genero le fatture correlate
					listFatture = new List<Z_FatturaMensileCAT__c>();

					for (ID catId : mapCAT.keySet()){
						listFatture.add(new Z_FatturaMensileCAT__c(	Name			= mensile.Name,
																	Z_CAT__c		= catId,
																	Z_Periodo__c	= mensile.Id));
					}

					System.debug('### PrefatturaController:generaFatture() - listFatture ' + listFatture);
					insert listFatture;

					Batch_PrefattureCAT.Params	param = new Batch_PrefattureCAT.Params();
					param.yearSelected	=	yearSelected;
					param.monthSelected	=	monthSelected;
					param.mensile		=	mensile;
					param.listFatture	=	listFatture;
					param.mapCat		=	mapCat;

                	update new User(id						= UserInfo.getUserId(),
                                    Z_BypassLookupFilter__c = true);
                	
					Batch_PrefattureCAT bpCAT = new Batch_PrefattureCAT(param);
					Database.executeBatch(bpCAT);
                	
					retPage = new PageReference('/'+mensile.Id);
					
			} catch (Exception ex) {

				if (ex instanceOf DMLException && ex.getDmlType(0)==StatusCode.DUPLICATE_VALUE)
					SystemMessage.messageWarning('Aggregato Pre-Fattura già presente per il mese: ' + mensile.Name);
				else 
					SystemMessage.messageError(ex.getMessage());
				
				Database.rollback(sp);
				mensile = mensile.clone(false);
			}
			
		}else
			SystemMessage.messageWarning('Specificare '+Z_AggregatoFattureMensili__c.Z_TipoPrefatt__c.getDescribe().getLabel());
		
		return retPage;
	}
}