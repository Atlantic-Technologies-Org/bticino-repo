/*
*	Autore: 		Roberto Dell'Acqua	
*	Data creazione:	24/03/2015
*	Descrizione:	Pagina di abnilitazione delle famiglie di sconto
*/
public class ConsoleFamigliaSconti_Controller {

	public Z_AbilitaFS__c		abFsSco {get; set;}
	public List<FamSconto>      listMfa{get; set;}	
		
	public  ConsoleFamigliaSconti_Controller(){
		
		// Roberto
		loadMfa();
	}
	
	// Legge Mcrofamiglie a fam.sconto da product2
	void loadMfa() {
	
		abFsSco = new Z_AbilitaFS__c();
	
		listMfa = new List<FamSconto>();
		map<id,FamSconto> maplistMfa = new map<id,FamSconto>(); 
					
		List<Product2> lprod = [Select id, name, productcode, Z_FSDescr__c, Z_MKO_Dedicato__c 
		                          from product2 
		                         where recordTypeId = :cost.RECORD_TYPE_MACROFAMIGLIA 
		                           and isActive = true
		                           order by productcode ];
		                           
		map<String ,   Z_AbilitaFS__c> mapAbilitazioneFs = new map<String ,   Z_AbilitaFS__c>();
		               
		List<Z_AbilitaFS__c> lfamsco = [Select id, name, Z_FSconto__c, Z_Abilitata__c , 
											   Z_Obsoleta__c, Z_MFA__c, Z_Abilita_Sconto_1__c,
											   Z_Abilita_Sconto_2__c, Z_Abilita_Sconto_3__c,
											   Z_Abilita_Sconto_4__c, Z_Abilita_Sconto_AM25__c 
										  from Z_AbilitaFS__c];
							
		// Carica i flag di abilitazione degli sconti
		if (!lfamsco.IsEmpty()) {
			setAbilitaSconti( lfamsco );
		}								  
		
		for (Z_AbilitaFS__c abFsco :lfamsco ) {		
			mapAbilitazioneFs.put(abFsco.name, abFsco);
		}
		                    
		String fsco;
		famSconto fsobj;
		
		for ( Product2 pr :lprod ) {
			 fsobj = new famSconto();
			 fsco = pr.Z_FSDescr__c;
			 if (string.isNotBlank(fsco) ) 
				 for ( string fs :fsco.split(';')) {
				 	string codfsco;
				 	string descfsco;
				 	integer j = 0;
				 	for ( string value :fs.split('-')){
				 		if (j == 0 )
				 			codfsco = value;
				 		else
				 			descfsco = value;		
				 		j++;
				 	}
				 	
				 	if (mapAbilitazioneFS.containsKey(codfsco)) {
				 		Z_AbilitaFS__c tmpFs = mapAbilitazioneFS.get(codfsco);
				 		fsObj.lfsco.Add(new Z_AbilitaFS__c(id = tmpFs.id, 
				 		                                   name = tmpFs.name, 
				 		                                   Z_FSconto__c = tmpFs.Z_FSconto__c, 
				 		                                   Z_MFA__c = tmpFs.Z_MFA__c,
				 		                                   Z_Abilitata__c = tmpFs.Z_Abilitata__c,
				 		                                   Z_Obsoleta__c = tmpFs.Z_Obsoleta__c) );
				 	} else	
				 		fsObj.lfsco.Add(new Z_AbilitaFS__c(name=codfsco, Z_FSconto__c =descfsco, Z_MFA__c = pr.id) );
				 }
			 
			 fsObj.mfa = pr;
			 listMfa.Add(fsObj);
			 
			 maplistMfa.put(pr.id,fsObj);
			 	 
		}		

		CheckFamOld(lfamsco, maplistMfa);
		
	} 
	
	// Carica il falg di abilitazione degli Sconti
	void setAbilitaSconti( list<Z_AbilitaFS__c> lfamsco ) {
	
		abFsSco.Z_Abilita_Sconto_1__c = lfamsco[0].Z_Abilita_Sconto_1__c;
		abFsSco.Z_Abilita_Sconto_2__c = lfamsco[0].Z_Abilita_Sconto_2__c;
		abFsSco.Z_Abilita_Sconto_3__c = lfamsco[0].Z_Abilita_Sconto_3__c;
		abFsSco.Z_Abilita_Sconto_4__c = lfamsco[0].Z_Abilita_Sconto_4__c;
		abFsSco.Z_Abilita_Sconto_AM25__c = lfamsco[0].Z_Abilita_Sconto_Am25__c;
		
	} 
	
	
	void CheckFamOld(List<Z_AbilitaFS__c> lfamsco, map<id, FamSconto> maplistMfa  ) {
	
	
	for (Z_AbilitaFS__c lfsc :lfamsco ){
		
		if (maplistMfa.containsKey(lfsc.Z_MFA__c) ) {
			
			FamSconto tmpFamSco = maplistMfa.get(lfsc.Z_MFA__c) ;
			boolean found = false;
			
			for (Z_AbilitaFS__c fs :tmpFamSco.lfsco){
				
				if (fs.name == lfsc.name ) {
					found = true;
					break;
				}
			}
			
			if (!found)  {
				tmpFamSco.lfsco.Add(lfsc);
				lfsc.Z_Abilitata__c = false;
				lfsc.Z_Obsoleta__c = true; 		                                   
			}
			
		} else  {
			
		}		
	}
	
	}
	
	
	
	public class famSconto {
		
		public Product2 mfa {get;set;} 
		public list <Z_AbilitaFS__c> lfsco {get;set;}
		
		public famSconto() {
			lfsco = new  list <Z_AbilitaFS__c>();
		}
	}
	
	
	public void salva(){
		
		list <Z_AbilitaFS__c> tmpList = new list <Z_AbilitaFS__c>();
		
		try {
		
			for (famSconto  fs : listMfa) {
				
				for( Z_AbilitaFS__c fsabil : fs.lfsco) {
					fsabil.Z_Abilita_Sconto_1__c = abFsSco.Z_Abilita_Sconto_1__c;
					fsabil.Z_Abilita_Sconto_2__c = abFsSco.Z_Abilita_Sconto_2__c;
					fsabil.Z_Abilita_Sconto_3__c = abFsSco.Z_Abilita_Sconto_3__c;
					fsabil.Z_Abilita_Sconto_4__c = abFsSco.Z_Abilita_Sconto_4__c;
					fsabil.Z_Abilita_Sconto_AM25__c = abFsSco.Z_Abilita_Sconto_AM25__c;
				}
				
				tmpList.AddAll(fs.lfsco);

			}
			
			if (!tmpList.IsEmpty() ) { 
				upsert tmpList;
				systemMessage.messageConfirm('Salvataggio avvenuto Correttamente');
			}
		} catch (exception e)
		{
			systemMessage.messageError(e.getMessage());
		}	
	}
	
	public PageReference indietro(){
		return new PageReference('/apex/adminTabs');
	}
	 	
}