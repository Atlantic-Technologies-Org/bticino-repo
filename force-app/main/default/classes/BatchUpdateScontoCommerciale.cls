/*
se metto sconto finale in una oli devo riapplicare lo sconto a tutte le righe di preventivo che hanno costruito oli.
Z_scontoCommerciale__c
modalità batch
*/

global class BatchUpdateScontoCommerciale implements Database.Batchable<sObject> {
	global Set<Id> optyIdSet;
	global Set<Id> oliIdSet;
	global Set<Id> righeIdSetProcessed;

	global BatchUpdateScontoCommerciale(Set<Id> setOptyIdFromTrigger,Set<Id> setOlIdFromTrigger) {
		optyIdSet = setOptyIdFromTrigger;
		oliIdSet = setOlIdFromTrigger;
		righeIdSetProcessed = new Set<Id>();
	}

    global Database.QueryLocator start(Database.BatchableContext context) {
        //return Database.getQueryLocator([SELECT OpportunityId, OliType__c, ScontoFinale__c FROM OpportunityLineItem WHERE Id in:oliIdSet]);

		return Database.getQueryLocator([SELECT Id, Z_Offerta__r.Opportunity__c, Z_PrezzoCommerciale__c, Z_PrezzoListinoFisso__c, Z_DimA__c, Z_DimB__c, Z_DimC__c, Z_DimU__c, Z_Sconto__c, GeneratedOliType__c, Z_ScontoCommerciale__c, Z_Prodotto__c, FamigliaNegoziazioneSottogruppo__c, Z_PrezzoUnitarioVariabile__c, Z_Offerta__r.Z_Sconto__c FROM Z_RigaOfferta__c WHERE Z_Offerta__r.Opportunity__c in:optyIdSet]);
    }

    global void execute(Database.BatchableContext context, List<sObject> scope) {
		List<Z_RigaOfferta__c> righeList = scope;

		Utility__c utilityCS = Utility__c.getInstance();
		String idProdQMC = utilityCS.IdQMC__c;
		if(righeList.size()>0){
			List<Z_RigaOfferta__c> righeToUpdate = new List<Z_RigaOfferta__c>();
			List<OpportunityLineItem> oliToUpdate = new List<OpportunityLineItem>();
			Set<Id> optyIdSet = new Set<Id>();
			for(Z_RigaOfferta__c riga : righeList){
				optyIdSet.add(riga.Z_Offerta__r.Opportunity__c);
			}

		//	system.debug('Debug4ScontoFinale BatchDebug vs ' + VariabiliStatiche.idRigaOliType4Batch);


			//system.debug('Debug4ScontoFinale BatchDebug righeList ' + righeList);
			List<Id> processedRowId = new List<Id>();
			List<OpportunityLineItem> oliList = [SELECT Id, OpportunityId, OliType__c, ScontoFinale__c, ProcessedByBatchUpdSC__c, Product2Id, OliByRows__c, OliByRows2__c FROM OpportunityLineItem WHERE Id in :oliIdSet];
				for(OpportunityLineItem oli : oliList){
					for(Z_RigaOfferta__c riga : righeList){
						String textArea1 = String.isNotBlank(oli.OliByRows__c)?oli.OliByRows__c:'';
						String textArea2 = String.isNotBlank(oli.OliByRows2__c)?oli.OliByRows2__c:'';
						String totalTextArea = textArea1+textArea2;

	                    if(riga.Z_Offerta__r.Opportunity__c==oli.OpportunityId && !processedRowId.contains(riga.Id) && ((String.isNotBlank(totalTextArea) && totalTextArea.contains(riga.Id)) || riga.GeneratedOliType__c== oli.OliType__c)){

							if((oli.OliType__c=='Canvass' &&  riga.Z_Prodotto__c == oli.Product2Id) ||
							   (oli.OliType__c=='PrezzoNetto' && riga.Z_Prodotto__c == oli.Product2Id) ||
							   (oli.OliType__c=='QMC') ||
									(oli.OliType__c=='NegoziazioneArticolo' && riga.Z_Prodotto__c == oli.Product2Id) ||
							   (oli.OliType__c=='NoPrezzoNetto' && riga.FamigliaNegoziazioneSottogruppo__c == oli.Product2Id)
							  ){
								system.debug('Debug4ScontoFinale BatchDebug ' + oli.OliType__c + ' riga: ' + riga + ' oli: ' + oli);
								//if(oli.ScontoFinale__c != riga.Z_Offerta__r.Z_Sconto__c){
									riga.Z_ScontoCommerciale__c = oli.ScontoFinale__c;
									Decimal prezzoListino = riga.Z_PrezzoListinoFisso__c!=null?riga.Z_PrezzoListinoFisso__c:0;
									Decimal dimA = riga.Z_DimA__c!=null?riga.Z_DimA__c:0;
									Decimal dimB = riga.Z_DimB__c!=null?riga.Z_DimB__c:0;
									Decimal dimC = riga.Z_DimC__c!=null?riga.Z_DimC__c:0;
									Decimal dimU = riga.Z_DimU__c!=null?riga.Z_DimU__c:0;
									Decimal prezzoUnitarioVariabile = riga.Z_PrezzoUnitarioVariabile__c!=null?riga.Z_PrezzoUnitarioVariabile__c:0;
									riga.Z_PrezzoCommerciale__c = (1-(riga.Z_ScontoCommerciale__c/100))*(prezzoListino+(dimA+dimB+dimC+dimU)*prezzoUnitarioVariabile/1000);
								//}


								righeToUpdate.add(riga);
								riga.ProcessedByBatchUpdSC__c = true;
								oli.ProcessedByBatchUpdSC__c = true;
								righeIdSetProcessed.add(riga.Id);

								if(!oliToUpdate.contains(oli))
									oliToUpdate.add(oli);

								processedRowId.add(riga.Id);
							}

						}
	                }

			}
			Database.SaveResult[] updRigheList = Database.update(righeToUpdate, false);
			Database.SaveResult[] updOliList = Database.update(oliToUpdate, false);

			//update righeToUpdate;
			//update oliToUpdate;
		}
	}

    global void finish(Database.BatchableContext context) {
		system.debug('Debug4ScontoFinale BatchDebug finish ');

		List<AsyncApexJob> batchErrors = [SELECT Id, ExtendedStatus FROM AsyncApexJob WHERE JobType = 'BatchApex' AND NumberOfErrors > 0 AND ParentJobId =: context.getJobId()];
		//Id templateId = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'BatchUpdateScontoTemplate' limit 1].Id;
		//String[] toAddresses = new String[] {'gnapoli@atlantic-technologies.com'};
		//String[] ccAddresses = new String[] {'ftrapani@atlantic-technologies.com'};

		//Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
		//mail.setToAddresses(toAddresses);
		//mail.setCcAddresses(ccAddresses);

		List<EmailBodyCustom__mdt> bodyCustomEmail = [SELECT BodyEmail__c, SubjectEmail__c FROM EmailBodyCustom__mdt WHERE DEveloperName = 'BatchUpdateScontoCommerciale'];
		String bodyEmail = bodyCustomEmail[0].BodyEmail__c;
		String subjectEmail = bodyCustomEmail[0].SubjectEmail__c;

		List<OpportunityLineItem> oliList = [SELECT ProcessedByBatchUpdSC__c, OpportunityId FROM OpportunityLineItem WHERE OpportunityId in :optyIdSet];
		List<Opportunity> opportunities = [SELECT Owner.Name, Id, Owner.Email, Name FROM Opportunity WHERE Id IN: optyIdSet];
		for(OpportunityLineItem oli : oliList){
			oli.ProcessedByBatchUpdSC__c = false;
		}

		for (Opportunity opty : opportunities) {
			Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
			//mail.setWhatId(opty.Id);
			//mail.setTargetObjectId('0032p00002TUuDMAA1');
			//mail.setTargetObjectId(opty.OwnerId);
			//Opportunity.OwnerFullName
			//mail.saveAsActivity = false;
			if (!Test.isRunningTest() && batchErrors.isEmpty()) {
				message.toAddresses = new String[] { opty.Owner.Email };
				message.subject = subjectEmail;
				message.setHtmlBody(bodyEmail.replace('__fullName__',opty.Owner.Name+',<br/>').replace('__optyName__',opty.Name).replace('__salutiBreak__','<br/>'));
				Messaging.SingleEmailMessage[] messages =   new List<Messaging.SingleEmailMessage> {message};
				Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
				if (results[0].success) {
					System.debug('The email was sent successfully.');
				} else {
					message.toAddresses = new String[] { 'admbticino@atlantic-technologies.com'};
					message.setHtmlBody('Batch BatchUpdateScontoCommerciale ERROR, Opportunity Id: ' + opty.Id + '<br/> Error: ' + batchErrors[0].ExtendedStatus + ' ' +  results[0].errors[0].message);
					Messaging.SingleEmailMessage[] messagesError =   new List<Messaging.SingleEmailMessage> {message};
					Messaging.SendEmailResult[] resultsError = Messaging.sendEmail(messagesError);
					//Messaging.sendEmail(new Messaging.SingleEmailMessage[]{resultsError});
					System.debug('The email failed to send: ' + resultsError[0].errors[0].message);
				}


				//mail.setTemplateId(templateId);
				//Messaging.sendEmail(new Messaging.SingleEmailMessage[]{mail});
			} else if (batchErrors.size() > 0){
				message.toAddresses = new String[] { 'admbticino@atlantic-technologies.com'};
				message.setHtmlBody('Batch BatchUpdateScontoCommerciale ERROR, Opportunity Id: ' + opty.Id + '<br/> Error: ' + batchErrors[0].ExtendedStatus);
				Messaging.sendEmail(new Messaging.SingleEmailMessage[]{message});
			}
		}
		update oliList;
    }
}