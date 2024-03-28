/**
*   Autore:         Andrea Borsani
*   Data creazione: 21/11/2012
*   Descrizione:    Trigger che gestisce gli eventi relativi all'oggetto "Riga Offerta"
*
*   Batch size:     200 record
*
**/
trigger RigaOfferta on Z_RigaOfferta__c (after insert,before insert,after update,before update){
    if(VariabiliStatiche.runTrigger && !VariabiliStatiche.skipForNegoziazione && !VariabiliStatiche.skipForReopen){
        if(Trigger.isBefore){

            if(Trigger.isInsert){
                system.debug('##MIRKOSIMONE::SONO IN BI INIZIO');
                //Arrontoda i valori inseriti dalla pagina "Definizione Prezzi"
                RigaOfferta.initCampi(Trigger.new, Trigger.oldMap);
                //07/09/2015:ABorsani:aggiunta istruzione
                RigaOfferta.RecuperaPrezziListino(Trigger.new);
                //SOSTITUZIONE WF
                RigaOfferta.cambioProdotto(Trigger.new, null);
                //system.debug('###MIRKOSIMONE INSERT');
                //RigaOfferta.aggiornaPrezzoVendita(Trigger.new, null);//NON SERVE MAI IN QUESTA POSIZIONE
                //SOSTITUZIONE PROCESS BUILDER
                RigaOfferta.costoLotti(Trigger.new, null);
                system.debug('##MIRKOSIMONE::SONO IN BI FINE');

                if(!VariabiliStatiche.skipMergeDuplicate){
                    RigaOfferta.mergeDuplicateRow(Trigger.new); //MRicotta BICSWT-1218
                }



            }else
                if(Trigger.isUpdate){

                        system.debug('##MIRKOSIMONE::SONO IN BU INIZIO');
                        //Arrontoda i valori inseriti dalla pagina "Definizione Prezzi"
                        if(!VariabiliStatiche.skipForUpdateNegoziazione ){


                            RigaOfferta.initCampi(Trigger.new, Trigger.oldMap);
                            //SOSTITUZIONE WF

                            Boolean isChangedProduct = false; //ftrapani verifico prima di qualsiasi query che le condizioni siano rispettate
                            for(Z_RigaOfferta__c newRiga : Trigger.new){
                                Z_RigaOfferta__c oldRiga =  (Trigger.oldMap).get(newRiga.Id);
                                if(String.isNotBlank(newRiga.Z_Prodotto__c) && newRiga.Z_Prodotto__c!=oldRiga.Z_Prodotto__c){
                                    isChangedProduct = true;
                                    break;
                                }
                            }

                            if(isChangedProduct){
                                RigaOfferta.cambioProdotto(Trigger.new, Trigger.oldMap);
                            }

                            //SOSTITUZIONE PROCESS BUILDER
                            RigaOfferta.costoLotti(Trigger.new, Trigger.oldMap);
                            RigaOfferta.aggiornaPrezzoVendita(Trigger.new, Trigger.oldMap);
                            if(!VariabiliStatiche.skipMergeDuplicate){
                                RigaOfferta.mergeDuplicateRow(Trigger.new); //MRicotta BICSWT-1218
                            }
                        }



                        system.debug('##MIRKOSIMONE::SONO IN BU FINE');


                }
        }
        if(Trigger.IsAfter){
            if(Trigger.isInsert){
                system.debug('##MIRKOSIMONE::SONO IN AI INIZIO');
                if(!VariabiliStatiche.skipDelete){
                    RigaOfferta.deleteDuplicateRow(Trigger.new);//MRicotta	BICSWT-1218
                }

                RigaOfferta.RecuperaPrezziListino2(Trigger.new);


                //RigaOfferta.prezzo4ServizioPreventivo(Trigger.new);
                //SOSTITUZIONE WF
                //RigaOfferta.cambioProdotto(Trigger.new, null)
                //SOSTITUZIONE PROCESS BUILDER
                //RigaOfferta.costoLotti(Trigger.new, null);
                system.debug('##MIRKOSIMONE::SONO IN AI FINE');
            }
            if(Trigger.isUpdate){
                system.debug('##MIRKOSIMONE::SONO IN AU INIZIO ' + Trigger.new.size());
                if(!VariabiliStatiche.skipDelete){
                    RigaOfferta.deleteDuplicateRow(Trigger.new);//MRicotta	BICSWT-1218
                }
                //07/09/2015:ABorsani:aggiunta istruzione
                if(!VariabiliStatiche.skipForUpdateNegoziazione) {
                    RigaOfferta.calcolaPrezziVariante(Trigger.new);
                }

                system.debug('##MIRKOSIMONE::SONO IN AU FINE');


                //SOSTITUZIONE WF
                //RigaOfferta.cambioProdotto(Trigger.new, Trigger.oldMap);
                //RigaOfferta.aggiornaPrezzoVendita(Trigger.new, Trigger.oldMap); TODO rivedere
                //SOSTITUZIONE PROCESS BUILDER
                //RigaOfferta.costoLotti(Trigger.new, Trigger.oldMap);
            }
        }
    }


}