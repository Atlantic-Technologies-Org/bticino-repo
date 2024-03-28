public  class UtilOli {
	public static void UpdateScontoCommerciale(Set<Id> optyIdSet, Set<Id> oliIdSet) {
		List<Z_RigaOfferta__c> righeList = [SELECT Id, Z_Offerta__r.Opportunity__c,Z_Offerta__r.Z_Stato__c, Z_PrezzoCommerciale__c, Z_PrezzoListinoFisso__c, Z_DimA__c, Z_DimB__c, Z_DimC__c, Z_DimU__c, Z_Sconto__c, GeneratedOliType__c, Z_ScontoCommerciale__c, Z_Prodotto__c, FamigliaNegoziazioneSottogruppo__c, Z_PrezzoUnitarioVariabile__c, Z_Offerta__r.Z_Sconto__c FROM Z_RigaOfferta__c WHERE Z_Offerta__r.Opportunity__c in:optyIdSet];

		Utility__c utilityCS = Utility__c.getInstance();
		String idProdQMC = utilityCS.IdQMC__c;
		if(righeList.size()>0){
			List<Z_RigaOfferta__c> righeToUpdate = new List<Z_RigaOfferta__c>();
			List<OpportunityLineItem> oliToUpdate = new List<OpportunityLineItem>();
			system.debug('Debug4ScontoFinale UtilOli oliIdSet ' + oliIdSet);
			system.debug('Debug4ScontoFinale UtilOli righeList ' + righeList);
			List<Id> processedRows = new List<Id>();
			List<Id> processedOliId = new List<Id>();
			List<OpportunityLineItem> oliList = [SELECT OpportunityId, ExtraPrezzoPreventivo__c, OliType__c, ScontoFinale__c, ProcessedByBatchUpdSC__c, Product2Id, OliByRows__c, OliByRows2__c, ScontoExtra__c FROM OpportunityLineItem WHERE CreatoDaWizard__c = true AND Id in :oliIdSet];
			for(OpportunityLineItem oli : oliList){
				for(Z_RigaOfferta__c riga : righeList){
					String textArea1 = String.isNotBlank(oli.OliByRows__c)?oli.OliByRows__c:'';
					String textArea2 = String.isNotBlank(oli.OliByRows2__c)?oli.OliByRows2__c:'';
					String totalTextArea = textArea1+textArea2;
					if(riga.Z_Offerta__r.Opportunity__c==oli.OpportunityId  &&
							!processedRows.contains(riga.Id) &&
							((String.isNotBlank(totalTextArea) && totalTextArea.contains(riga.Id)) || riga.GeneratedOliType__c== oli.OliType__c)){

						//system.debug('Debug4ScontoFinale UtilOli GeneratedOliType__c ' + oli.OliType__c + ' riga.Z_Prodotto__c: ' + riga.Z_Prodotto__c + ' oli.Product2Id: ' + oli.Product2Id + ' riga.FamigliaNegoziazioneSottogruppo__c ' + riga.FamigliaNegoziazioneSottogruppo__c);

						if(!righeToUpdate.contains(riga) &&
								(
										(oli.OliType__c=='Canvass' &&  riga.Z_Prodotto__c == oli.Product2Id) || (oli.OliType__c=='QMC') || (oli.OliType__c=='NegoziazioneArticolo' && riga.Z_Prodotto__c == oli.Product2Id) || (oli.OliType__c=='NoPrezzoNetto' && riga.FamigliaNegoziazioneSottogruppo__c == oli.Product2Id)
								)
						){
							//if(oli.ScontoFinale__c != riga.Z_Offerta__r.Z_Sconto__c){

							if(riga.Z_Offerta__r.Z_Stato__c != 'Ordine Acquisito'){//BICSWITCH non aggiona i preventivi in ordine acquisito



								///BICSWT-1230
								if(oli.OliType__c=='QMC'){ riga.Z_ScontoCommerciale__c = oli.ScontoExtra__c; //riga.Z_Sconto__c = oli.ScontoExtra__c;
								} else {
									Decimal rigaSc = riga.Z_Sconto__c!=null?riga.Z_Sconto__c:0;Decimal extraPrezzoPrev = oli.ExtraPrezzoPreventivo__c!=null?oli.ExtraPrezzoPreventivo__c:0;Decimal scontoFinaleCalcolato = (1-(1-rigaSc/100)*(1-extraPrezzoPrev/100))*100;
									riga.Z_ScontoCommerciale__c = scontoFinaleCalcolato;
								}

							}

							//riga.Z_ScontoCommerciale__c = oli.ScontoFinale__c;
							Decimal prezzoListino = riga.Z_PrezzoListinoFisso__c!=null?riga.Z_PrezzoListinoFisso__c:0;
							Decimal dimA = riga.Z_DimA__c!=null?riga.Z_DimA__c:0;
							Decimal dimB = riga.Z_DimB__c!=null?riga.Z_DimB__c:0;
							Decimal dimC = riga.Z_DimC__c!=null?riga.Z_DimC__c:0;
							Decimal dimU = riga.Z_DimU__c!=null?riga.Z_DimU__c:0;
							Decimal prezzoUnitarioVariabile = riga.Z_PrezzoUnitarioVariabile__c!=null?riga.Z_PrezzoUnitarioVariabile__c:0;
							//System.debug('##MIRKOPREZZOCOMMERCIALE UTILOLI INIZIO::riga.Z_PrezzoCommerciale__c::'+riga.Z_PrezzoCommerciale__c);
							riga.Z_PrezzoCommerciale__c = (1-(riga.Z_ScontoCommerciale__c/100))*(prezzoListino+(dimA+dimB+dimC+dimU)*prezzoUnitarioVariabile/1000);
							//}
							//System.debug('##MIRKOPREZZOCOMMERCIALE UTILOLI FINE::riga.Z_PrezzoCommerciale__c::'+riga.Z_PrezzoCommerciale__c);
							riga.ProcessedByBatchUpdSC__c = true;
							righeToUpdate.add(riga);
							processedRows.add(riga.Id);
						}
					}
				}
			}

			//RChinnici:31/01/2022 - BICSWT-1270, aggiunto popolamento errNegoziazione, il campo contiene errore altrimenti viene sbiancato
				system.debug('Debug4ScontoFinale UtilOli righeToUpdate ' + righeToUpdate);
				Database.SaveResult[] updRigheList = Database.update(righeToUpdate, false);
				Map<Id, String> mapIdOpty = new Map<Id, String>();
				Map<Id, Opportunity> mapIdOpportunities= new Map<Id, Opportunity>();
				Integer i=0;

				for (Database.SaveResult sr : updRigheList) {
					if (sr.isSuccess()) {
						// Operation was successful, so get the ID of the record that was processed
						System.debug('Successfully inserted account. Account ID: ' + sr.getId());
						Opportunity opp = new Opportunity(id = righeToUpdate.get(i).Z_Offerta__r.Opportunity__c);
						opp.ErrNegoziazione__c = '';
						mapIdOpportunities.put(opp.id, opp);
					}
					else {
						// Operation failed, so get all errors
						for(Database.Error err : sr.getErrors()) {mapIdOpty.put(righeToUpdate.get(i).Z_Offerta__r.Opportunity__c , err.getMessage());}
					}
					i++;
				}

			List<Opportunity> oppToUpdate = new List<Opportunity>();
			System.debug('mapIdOpty.values().isEmpty() '+mapIdOpty);
			if(!mapIdOpty.isEmpty()){
				System.debug('mapIdOpty.values().isEmpty() '+mapIdOpty.values());
				List<Custom_Log__c> listCustLog2Insert = new List<Custom_Log__c>();
				for(Id optyId : mapIdOpty.keySet()){
					Opportunity opp = new Opportunity(Id = optyId);opp.ErrNegoziazione__c = mapIdOpty.get(optyId);oppToUpdate.add(opp);
					Custom_Log__c custLog = new Custom_Log__c();String errorMessage =  mapIdOpty.get(optyId);Integer messageLenth = errorMessage.length();String sDescr = '';String sReq = '';String sResp = '';if(messageLenth > 300000){errorMessage=errorMessage.substring(0,300000);}messageLenth = errorMessage.length();if(messageLenth>200000 && messageLenth<=300000){sDescr=errorMessage.substring(0,100000);sReq=errorMessage.substring(100000,200000);sResp=errorMessage.substring(200000,errorMessage.length());}if(messageLenth>100000 && messageLenth<=200000){sDescr=errorMessage.substring(0,100000);sReq=errorMessage.substring(100000,errorMessage.length());}if(messageLenth>0 && messageLenth<=100000){sDescr=errorMessage.substring(0,errorMessage.length());}
					custLog = CustomLog.logDBGenerate(false,'BS_UnisciPreventivi','createFutureOLI',sDescr,sReq,sResp,optyId);
					listCustLog2Insert.add(custLog);


				}
				update oppToUpdate;
				insert listCustLog2Insert;
			}
			if(!mapIdOpportunities.isEmpty()) {
				update mapIdOpportunities.values();
			}
		//
		}
	}
}