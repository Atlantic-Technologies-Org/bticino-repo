/**
*   Autore:         Andrea Borsani
*   Data creazione: 15/09/2015
*   Descrizione:    Effettua la clonazione dei gruppi e delle righe per le offerte specificate per le offerte selezionate
**/
global class Batch_ClonaOfferta implements Database.Batchable<SOBject>, Database.Stateful {

	//global List<Id> listIdOff= new List<Id>();
	global Map<Id, Z_Offerta__c> mapOffClone = new Map<Id, Z_Offerta__c>();
	global Map<Id, List<Id>> mapOffOrig_OffClone = new Map<Id, List<Id>>();
	global Map<Id,Id> mapEstListPb = new Map<Id,Id>();
	global Map<Id, String> mapIdOffOrig;
	global Map<Id, String> mapIdOffRes = new Map<Id, String>();
	
	Map<Id,Set<Id>> mapOffInvalidProductId = new Map<Id,Set<Id>>();

	//public Batch_ClonaOfferta(List<Id> listIdOffOrig){
	public Batch_ClonaOfferta(Map<Id, String> mapIdOffOrig){
		
		if(mapIdOffOrig!=null && !mapIdOffOrig.isEmpty()){
			system.debug('mapIdOffOrig : '+mapIdOffOrig);
			this.mapIdOffOrig = mapIdOffOrig;
			
			
			//02/02/2017:ABorsani: aggiunto campo Z_Tipo__c per filtro catalogo estero
			for(Z_Offerta__c off: [SELECT Id, Z_RichiestaPrevOrig__c,Name, Z_Listino_ID__c, Z_Listino__c, Z_Listino__r.Z_Listino__c,
									Z_ListinoGG__c, Z_ListinoGG__r.Z_Listino__c, Z_ListinoGG_ID__c, Z_Tipo__c/*, Opportunity__r.Vendita_Diretta__c // BICSWITCHON aggiungere HW */
								FROM Z_Offerta__c WHERE Id IN :mapIdOffOrig.keySet()]){

				//listIdOff.add(off.Z_RichiestaPrevOrig__c);                    
				mapOffClone.put(off.Id, off);

				if(!mapOffOrig_OffClone.containsKey(off.Z_RichiestaPrevOrig__c)){mapOffOrig_OffClone.put(off.Z_RichiestaPrevOrig__c, new List<Id>{off.Id});}
				else{mapOffOrig_OffClone.get(off.Z_RichiestaPrevOrig__c).add(off.Id);}
					
			}

			//Recupero tutte le estensioni dei listini
            for(Z_Listino__c listino: [select id, name, Z_Listino__c from Z_Listino__c order by name]){mapEstListPb.put(listino.Id,listino.Z_listino__c);}
				
		}   
	}

	global Database.QueryLocator start(Database.BatchableContext bc){
			return Offerta_Utils.retrieveGruppiOfferta(mapOffOrig_OffClone.keySet());
	}

	global void execute(Database.BatchableContext info,List<Z_Gruppo_offerta__c> listGrp) {
		//MRigamonti 16/052019 Scorporata la logica su Utils
		Offerta_Utils.errorWrap result = Offerta_Utils.clonaGruppiRigheOfferta(mapOffClone.values()[0], listGrp[0], mapIdOffOrig.values()[0], mapOffInvalidProductId, mapIdOffRes);
		mapOffInvalidProductId = result.mapOffInvalidProductId;
		mapIdOffRes = result.mapIdOffRes;
	}

	global void finish(Database.BatchableContext bc){
	
		//Verifico se siamo nella sanbox o in produzione
		//Boolean isSandbox = [select id, isSandbox
		//                   from Organization
		//                   where id=:userInfo.getOrganizationId()].isSandbox;

		//Verifico eventuali errori all'interno del batch
		AsyncApexJob aaj = [SELECT Id, NumberOfErrors, CreatedBy.Email
							FROM AsyncApexJob 
							WHERE Id =:bc.getJobId() and jobType!='BatchApexWorker'];

		List<Z_Offerta__c> listOff = new List<Z_Offerta__c>();

		Messaging.SingleEmailMessage mail;
		List<Messaging.SingleEmailMessage> listMail = new List<Messaging.SingleEmailMessage>();

		//*** ESTRAZIONE MODELLI DI POSTA PER LA NOTIFICA ***
		Email__c emCS = Email__c.getInstance();
		List<String> listETNames = new List<String>();

		if(emCS.MailRevOffProdKO__c!=null)
			listETNames.add(emCS.MailRevOffProdKO__c);

		if(emCs.MailRevOffProdOK__c!=null)
			listETNames.add(emCS.MailRevOffProdOK__c);
	
		Id etOKId, etKOId, etId;
		for(EmailTemplate et: [SELECT id, developername FROM EmailTemplate WHERE developerName IN :listETNames]) {if(et.developerName==emCS.MailRevOffProdKO__c){etKOId = et.Id;} else if(et.developerName==emCS.MailRevOffProdOK__c){etOKId= et.Id;}}

		String body;
		for(Z_Offerta__c off: mapOffClone.values()){
		
			etId = null;
			mail = new Messaging.SingleEmailMessage();
			mail.setTargetObjectId(UserInfo.getUserId());
			mail.setWhatId(off.Id);
			
			//Invio l'email con l'esito del batch in caso di errore
			if(aaj.NumberOfErrors>0){etId = etKOId;}else{etId = etOKId;}

			mail.setUseSignature(false);
			mail.setSaveAsActivity(false);

			if(etId!=null){mail.setTemplateId(etId);listMail.add(mail);}
			listOff.add(new Z_Offerta__c(Id= off.Id, Z_MassLoading__c=false));

			//Generazione allegato di segnalazione scarti
			if(aaj.NumberOfErrors==0 && mapIdOffRes.containsKey(off.Id)){

				body = 'Prodotti scartati\n';
                for(String prdMsg: mapIdOffRes.get(off.Id).split(';')){body+='\t'+prdMsg+'\n';}
					
				Messaging.Emailfileattachment temp = new Messaging.Emailfileattachment();
				temp.setBody(Blob.valueOf(body));
				temp.setFileName('Scarti '+off.Name+'.txt');
				temp.setContentType('text/plain');
				mail.setFileAttachments(new List<Messaging.Emailfileattachment>{temp});
				
			}
		} //for(Z_Offerta__c off:

        if(!listMail.isEmpty()){Messaging.sendEmail(listMail);}
		update listOff;
	}
}