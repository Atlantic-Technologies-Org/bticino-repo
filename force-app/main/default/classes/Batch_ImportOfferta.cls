/**
*   Autore:         Andrea Borsani
*   Data creazione: 18/04/2018
*   Descrizione:    Importa l'offerta selezionata, comprensiva di gruppi e righe, sostituendo il contenuto su una esistente
*
**/
public class Batch_ImportOfferta implements Database.Batchable<SOBject>, Database.Stateful {
    
    @testVisible
    static boolean 	isTestExc 	= false;
    
    @testVisible
    static String	testExcMsg	= 'Msg for exception';
    
	public Params param;
    
    public Batch_ImportOfferta(Params param){
    	
    	this.param = param;
    }
    
	public Database.QueryLocator start(Database.BatchableContext bc){
		
		if(param.runImportTestataOff){
			
			return Database.getQueryLocator([select id
										 	from Z_Offerta__c
									 	 	where Id= :param.offertaId2Import]);
		}else
			if(param.runImportGruppi){
				
				Id off2ImportId = param.offertaId2Import;
				
				//Definisco la query per estrarre i gruppi dall'offerta originale
				String query = 'Select '+Util.createQueryWritableFields(Schema.SObjectType.Z_Gruppo_offerta__c.fields.getMap());
				query +=',Z_Gruppo_offerta__c.Z_Offerta__r.Z_Tipo__c '+
						' From Z_Gruppo_offerta__c '+
				        'Where Z_Offerta__c = :off2ImportId';
				return Database.getQueryLocator(query);
				
			}
		else
			if(param.runImportRighe){
				
				Id off2ImportId = param.offertaId2Import;
				
				String query = 'select '+ Util.createQueryWritableFields(Schema.SObjectType.Z_RigaOfferta__c.fields.getMap())+
							 ' from Z_RigaOfferta__c '	+
							 'where Z_Offerta__c= :off2ImportId '+
							 'order by Z_posizione__c';
				
				return Database.getQueryLocator(query);
			}
		else
			return Database.getQueryLocator([select id
    										 from Z_RigaOfferta__c
    									 	 where id='000000000000000']);
	}
    
    public void execute(Database.BatchableContext bc, List<sObject> listsObj){
    	
		if(param.runImportTestataOff){
			
			//Cancellazione gruppi esistenti offerta nuova affinché l'importazione ne sia la copia
			Offerta_ImportOfferta.deleteGruppiOfferta(param.offertaId2Process);
			//
			
			List<Z_Offerta__c> listOff = (List<Z_Offerta__c>) listsObj;
			
			Z_Offerta__c selOff = Offerta_Utils.recuperaOfferta(listOff[0].Id);
			
			Offerta_ImportOfferta.updateTestataOfferta(selOff, param.offertaId2Process);
			
			//Utilizzato per copertura metodi di test
			if(isTestExc)
				throw new MyException(testExcMsg);
			//
		}else
			if(param.runImportGruppi){
				
				List<Z_Gruppo_Offerta__c> listGrpOff 	= (List<Z_Gruppo_Offerta__c>) listsObj;
				List<Z_Gruppo_Offerta__c> listGrpClone 	= new List<Z_Gruppo_Offerta__c>();
				
				Map<Id, CustGrp> mapCustGrp = param.mapCustGrp;
				
				CustGrp 			cg;
				Z_Gruppo_Offerta__c grpOffNew;
				
				for(Z_Gruppo_Offerta__c grpOff: listGrpOff){
					
					//Generazione struttura con legame tra il gruppo originale e clonato
					cg = new CustGrp(grpOff);
					
					mapCustGrp.put(grpOff.Id, cg);
					
					grpOffNew 				= cg.grpNew;
					grpOffNew.Z_Offerta__c 	= param.offertaId2Process;
					listGrpClone.add(grpOffNew);
				}
				
				insert listGrpClone;
				
			}
		else
			if(param.runImportRighe){
				
				List<Z_RigaOfferta__c> listRigheOff = (List<Z_RigaOfferta__c>) listsObj;
								
				List<Z_RigaOfferta__c> 	listRigheOffNew	= new List<Z_RigaOfferta__c>();
				Map<Id, CustGrp> 		mapCustGrp 		= param.mapCustGrp;
				Set<Id> 				setIdProd 		= new Set<Id>();
				
				CustGrp 			cg;
				Z_RigaOfferta__c	rigaOffNew;
				
				for(Z_RigaOfferta__c rigaOff: listRigheOff){
					
					//Recupero il gruppo di riferimento
					cg = mapCustGrp.get(rigaOff.Z_GruppOfferta__c);
					
					rigaOffNew 						= rigaOff.clone(false);
					Offerta_Utils.clearFieldsRigaOffertaAfterClone(rigaOffNew);
					
					rigaOffNew.Z_Offerta__c 		= cg.grpNew.Z_Offerta__c;
					rigaOffNew.Z_GruppOfferta__c 	= cg.grpNew.Id;
					
					listRigheOffNew.add(rigaOffNew);
				}
				
				insert listRigheOffNew;
				
				//Aggiorno ulteriormente affinchè le regole di flusso NON intervengano
				update listRigheOffNew;
			}
    	
    }
    
    public void finish(Database.BatchableContext bc){
    	
    	//Controllo errori
    	AsyncApexJob aaj 	= Util_Batch.checkJobResult(bc.getJobId());
    	boolean isSuccess 	= (aaj.NumberOfErrors==0);
    	
		if(isSuccess){
			
	    	if(param.runImportTestataOff){
	    		
	    			param.runImportTestataOff 	= false;
		    		param.runImportGruppi		= true;
		    		
		    		database.executeBatch(new Batch_ImportOfferta(param));
	    		
	    	}else
				if(param.runImportGruppi){
					
					param.runImportGruppi 	= false;
		    		param.runImportRighe	= true;
		    		
		    		database.executeBatch(new Batch_ImportOfferta(param));
					
			}else
				if(param.runImportRighe){
			
					stopBatch(isSuccess);
			}
			
		}else
			stopBatch(isSuccess);
    	
    }
    
    void stopBatch(boolean isSuccess){
    	
    	system.debug('$$$ finish ');
    	
		//Check errori
		List<Z_Offerta__c> listOff = [select id
										from Z_Offerta__c
										where id= :param.offertaId2Process];
		
		if(!listOff.isEmpty())
			sendEmail(isSuccess, listOff[0]);
			
    }
    
    void sendEmail(boolean isSuccess, Z_Offerta__c off){
		
		Messaging.SingleEmailMessage mail;
		List<Messaging.SingleEmailMessage> listMail = new List<Messaging.SingleEmailMessage>();
		
		//*** ESTRAZIONE MODELLI DI POSTA PER LA NOTIFICA ***
		Email__c emCS = Email__c.getInstance();
		List<String> listETNames = new List<String>();
		
		if(emCS.MailRevOffProdKO__c!=null)
			listETNames.add(emCS.MailBatchImportOffFail__c);
			
		if(emCs.MailRevOffProdOK__c!=null)
			listETNames.add(emCS.MailBatchImportOffSucc__c);
		
		Id etOKId, etKOId, etId;
		for(EmailTemplate et: [select id, developername
							   from EmailTemplate
							   where developerName in :listETNames])
			if(et.developerName==emCS.MailBatchImportOffFail__c)
				etKOId = et.Id;
			else
				if(et.developerName==emCS.MailBatchImportOffSucc__c)
					etOKId= et.Id;
		
		String body;
		etId = !isSuccess? etKOId: etOKId;
		
		system.debug('$$$ etId '+etId+' - etKOId '+etKOId+' - etOKId '+etOKId);
		
        mail = new Messaging.SingleEmailMessage();
        mail.setTargetObjectId(UserInfo.getUserId());
        //mail.setTargetObjectId('005200000018QlG');
		//mail.setToAddresses(new List<String>{''});
        mail.setWhatId(off.Id);
        
        mail.setUseSignature(false);
		mail.setSaveAsActivity(false);
		
		if(etId!=null){
			mail.setTemplateId(etId);
			listMail.add(mail);
		}
		
		//Si determina la fine dell'operazione
		update new Z_Offerta__c(Id					= off.Id,
								Z_MassProcessing__c = false);
		
		if(!listMail.isEmpty())
    		Messaging.sendEmail(listMail);
	}
	
	public class CustGrp{
		
		public Z_Gruppo_offerta__c 		grpOrig;
		public Z_Gruppo_offerta__c 		grpNew;
		
		public CustGrp(Z_Gruppo_offerta__c grpOrig){
			
			this.grpOrig 	= grpOrig;
			grpNew 			= grpOrig.clone(false);
			grpNew.Z_Offerta__c = null;
			Offerta_Utils.clearFieldsGrpOffertaAfterClone(grpNew);
		}
	}
    
    public class Params{
    	
    	public boolean 	runDeleteOldRighe 	= false;
    	public boolean 	runDeleteOldGruppi 	= false;
    	public boolean	runImportTestataOff = false;
    	public boolean 	runImportGruppi		= false;
    	public boolean 	runImportRighe		= false;
    	
    	public Id		pbeId;
    	public Id 		estListId;
    	
    	public Id		offertaId2Process;
    	public Id		offertaId2Import;
    	
    	Map<Id, CustGrp> mapCustGrp	= new Map<Id, CustGrp>();
    }
}