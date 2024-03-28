/*
*	Autore: 		Andrea Borsani
*	Data creazione: 04/06/2012
*	Descrizione:	Batch utilizzato per completare il processo di generazione delle fatture CC.
*					Lo scopo del batch è quello di legare i tkt alle voci presenti nella fattura CC.
*					
*					Una volta che il batch viene ultimato, l'utente viene notificato con un messaggio
*					
*
*/
global class Batch_FattureCC implements Database.Batchable<SObject> {

	Map<Id,Case> 	mapTkt;
	Z_FatturaCC__c 	fattCC;
	
	global boolean isTest = false;

	public Batch_FattureCC(Map<Id,Case> mapTkt, Z_FatturaCC__c fattCC){
		
		this.mapTkt = mapTkt;
		system.debug('$$$ mapTkt.size() '+mapTkt.size());
		this.fattCC	= fattCC;
	}
	
	global Database.Querylocator start(Database.BatchableContext bc){
		
		if(mapTkt.isEmpty())
			return null;
		else{
		
			List<Id> listId = new List<Id>();
			listId.addAll(mapTkt.keySet());
			
			return Database.getQueryLocator('select id from Case '+
											'where id in :listId '+ (isTest?'limit 10':''));
		}
	}
	
	global void execute(Database.BatchableContext bc, List<Case> listTkt){
		
		List<Case> listTmpTkt = new List<Case>();
		system.debug('$$$ listTkt.size() '+listTkt.size());
		for(Case tkt: listTkt)
			listTmpTkt.add(mapTkt.get(tkt.Id));
			
		system.debug('$$$ listTmpTkt.size() '+listTmpTkt);
		
		//Aggiorno i tkt affinché siano collegati alle rispettive voci di dettaglio fatturazione
		VariabiliStatiche.runFatturazioneCC = true;
		update listTmpTkt;
	}
	
	global void finish(Database.BatchableContext bc){
		
		boolean isErrorUpdUser = false;
		String 	msgErrorUpdUser;
		
		try{
			//02/05/2012:ABorsani: riabbasso il flag Z_BypassLookupFilter__c
			//	alla fine della generazione della fattura CC
			User us = new User(id = UserInfo.getUserId());
			us.Z_BypassLookupFilter__c = false;
			update us;
		}catch(Exception e){
			isErrorUpdUser = true;
			msgErrorUpdUser = ''+e;
		}
		
		//Verifico eventuali errori all'interno del batch
		AsyncApexJob aaj = [SELECT Id, NumberOfErrors, CreatedBy.Email
      					FROM AsyncApexJob WHERE Id =:bc.getJobId() and jobType!='BatchApexWorker'];
		
		boolean isErrorDelFatt = false;
		String 	msgErrorDelFatt;
		if(aaj.NumberOfErrors>0)
			try{
				//Cancello la fattura CC
				delete fattCC;
			}catch(Exception e){
				isErrorDelFatt = true;
				msgErrorDelFatt	= ''+e;
			}
		
	   //Invio l'email con l'esito dell'aggiornamento dei tkt
	   Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
	   mail.setToAddresses(new String[] {aaj.CreatedBy.Email});
	   mail.setSubject('BIC: Associazione Ticket-Voci fattura CC ' + fattCC.Z_NumOrdine__c);
	   mail.setPlainTextBody('L\'associazione dei ticket '+
	   	(aaj.NumberOfErrors==0? ' è avvenuta correttamente.' : 
	   		('NON è avvenuta per un problema su '+aaj.NumberOfErrors+' ticket. '+
	   		(isErrorDelFatt? ('A causa del seguente motivo non è stato possibile rimuovere la fattura appena generata:'+
	   		  msgErrorDelFatt+'. Cancellare manualmente la fattura e rigenerarla.'): '')+
	   		'Contattare l\'amministratore di sistema.'))+
	   	(isErrorUpdUser?('Per il seguente motivo non sono stati disattivati i filtri di lookup per la propria utenza:'+
	   		msgErrorUpdUser+'.Contattare immediatamente l\'amministratore di sistema'):'')	   	
	   );
	   Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
	}
	
}