/***
*	Autore:			-
*	Data creazione:	14/09/2019
*	Descrizione:	Trigger che contiene le logiche relative all'oggetto Trattativa__c
*	Classi di test: TEST_TrattativaHandler
*	
**/
trigger Trattativa on Trattativa__c (before insert, after insert, before update,after update, before delete) {

    Boolean userDisattivaTrigger = [SELECT Z_Disattiva_Trigger__c FROM User WHERE Id =: UserInfo.getUserId() LIMIT 1].Z_Disattiva_Trigger__c;
    if(userDisattivaTrigger){return;}

    if(Trigger.isBefore ){
        if(VariabiliStatiche.runTriggerTrattative){//BICSWT-978

            if(Trigger.isUpdate){
                TrattativaHandler.checkValidCampaign(Trigger.new,Trigger.oldMap);
                TrattativaHandler.approvaSoglia(Trigger.new, Trigger.oldMap);
                TrattativaHandler.setDettaglioRighe(Trigger.new, Trigger.oldMap);
                TrattativaHandler.setScontoMerce(Trigger.new,Trigger.oldMap);//BICSWITCHON POC2


                //03/10/2019:ABorsani: aggiunto IF per 29766 - Merge - account was not deleted
                if(!gestioneParcoUtenti.isRunParcoClienti()){

                    TrattativaHandler.bloccoErogazione(Trigger.new, Trigger.oldMap);
                    TrattativaHandler.CheckModalitaRecupero(Trigger.new, Trigger.oldMap);
                }
                //

                TrattativaHandler.CheckRevocaFlag(Trigger.new, Trigger.oldMap);
                TrattativaHandler.setRecordTypeOpty(Trigger.new, Trigger.oldMap);//BICSWITCHON POC3
                TrattativaHandler.checkErogataTrattativa(Trigger.new, Trigger.oldMap);
                TrattativaHandler.setAreaCompentenza(Trigger.new, Trigger.oldMap);//BICSWT-1020 MRicotta
                TrattativaHandler.setApprovatoreVertical(Trigger.new,Trigger.oldMap);//BICSWT-1261 MMARINELLI
                //TrattativaHandler.AddUltimoValoreFatturato(Trigger.new, Trigger.oldMap);//BICSWITCHON
            }else
                if(Trigger.isInsert){
                    TrattativaHandler.bloccoErogazione(Trigger.new, null);
                    TrattativaHandler.setScontoMerce(Trigger.new, null);//BICSWITCHON POC2
                    TrattativaHandler.setProgetto(Trigger.new);//BICSWITCHON POC3
                    TrattativaHandler.setRecordTypeOpty(Trigger.new, Trigger.oldMap);//BICSWITCHON POC3
                    TrattativaHandler.setAreaCompentenza(Trigger.new,null);//BICSWT-1020 MRicotta
                    TrattativaHandler.setApprovatoreVertical(Trigger.new,null);//BICSWT-1261 MMARINELLI
                }
            else
                if(Trigger.isDelete){

                    TrattativaHandler.deleteTratt(Trigger.old);
                }
        }
    }else if(Trigger.isAfter){
    	
        if(Trigger.isUpdate){
            if(VariabiliStatiche.runTriggerTrattative) {//BICSWT-978
                TrattativaHandler.sharingTrattativa(Trigger.new, Trigger.oldMap);
            }

            //SLantini::21/07/2021::BICSWT-1148 Cambio data validità trattative continuative
            TrattativaHandler.controlloCambioValiditaTrattativeContinuative(Trigger.new, Trigger.oldMap);
            
            TrattativaHandler.valorizzaDatiEconomici(Trigger.new, Trigger.oldMap);

            if(VariabiliStatiche.runTriggerTrattative) {//BICSWT-978
                //TrattativaHandler.soglia1Scost(Trigger.new, Trigger.oldMap);
                TrattativaHandler.chiusuraTrattativa(Trigger.new, Trigger.oldMap);//in sospeso
                TrattativaHandler.notificaChiusuraDaFlusso(Trigger.new, Trigger.oldMap);
                TrattativaHandler.accountChange(Trigger.new, Trigger.oldMap); 

                TrattativaHandler.creaFatturatoOneShotNC(Trigger.new, Trigger.oldMap); //BICSWITCHON
                TrattativaHandler.creaFatturatoContinuative(Trigger.new, Trigger.oldMap); //BICSWITCHON
                TrattativaHandler.creaFatturatoContinuativeAgg(Trigger.new, Trigger.oldMap); //BICSWITCHON
                TrattativaHandler.AggiornamentoFatturatoTargetFamiglia(Trigger.new, Trigger.oldMap); //BICSWITCHON

                TrattativaHandler.valorizzaVendutoOli(Trigger.new, Trigger.oldMap);

                //BICSWITCHON
                /*if(!TriggerUtilities.isDisableForUser()){

                    if(!Variabilistatiche.runFlagScontoMerce){

                        VariabiliStatiche.runFlagScontoMerce = true;
                        TrattativaHandler.updateFlagScontoMerce(Trigger.new, Trigger.oldMap);
                    }
                }*/
            }

        }else
	        if(Trigger.isInsert && VariabiliStatiche.runTriggerTrattative){//BICSWT-978
	        	
	            TrattativaHandler.sharingTrattativa(Trigger.new, null);
                //BICSWITCHON
	            /*TrattativaHandler.updateFlagScontoMerce(Trigger.new,null);*/

                //15/12/2021:ABorsani: commented for BICSWT-1262 BLOCCO CREAZIONE TRATTATIVE
                //VariabiliStatiche.runTriggerTrattative = false;//BICSWT-978
                //
	        }

    }
}