/**
*   Autore:         Rosa Pepe
*   Data creazione: 24/09/2012
*   Descrizione:    Trigger che gestisce tutti gli eventi relativi alle RIGHE MDN
*
**/
trigger RigheMDN on Z_Righe_MDN__c (after insert,after update, before insert, before update, before delete) {


    if(Trigger.isBefore){
        if(Trigger.isInsert){
           RigheMDN.checkCSFNProducts(Trigger.new, Trigger.oldMap);  //POC2 BICSWITCHON controllo sulle compatibilità tra squadre sui prodotti e famiglia negoziazione
            RigheMDN.checkMr4Products(Trigger.new, Trigger.oldMap);  //POC2 BICSWITCHON controllo sulle modalità di recupero ammesse sui prodotti
            RigheMDN.checkRigheMDN(Trigger.new, Trigger.oldMap);
            RigheMDN.ordinaRigheMDN(Trigger.new, Trigger.oldMap);
            RigheMDN.valorizzaCampiPromo(Trigger.new, Trigger.oldMap);
            RigheMDN.recuperaListinoPerClonate(Trigger.new);
            RigheMDN.setSemaforo(Trigger.new,null); 

        }
        if(Trigger.isUpdate && VariabiliStatiche.runTriggerRigheMDN){//BICSWITCHON aggiunta VariabiliStatiche.runTriggerRigheMDN
            RigheMDN.checkCSFNProducts(Trigger.new, Trigger.oldMap);  //POC2 BICSWITCHON controllo sulle compatibilità tra squadre sui prodotti e famiglia negoziazione
            RigheMDN.checkMr4Products(Trigger.new, Trigger.oldMap);  //POC2 BICSWITCHON controllo sulle modalità di recupero ammesse sui prodotti
            RigheMDN.ordinaRigheMDN(Trigger.new, Trigger.oldMap);
            RigheMDN.valorizzaCampiPromo(Trigger.new, Trigger.oldMap);
            RigheMDN.setSemaforo(Trigger.new, Trigger.oldMap);
        }
        if(Trigger.isDelete){
            RigheMDN.deleteRighe(Trigger.Old);
        }
    }
    if(Trigger.isAfter){
        if(Trigger.isInsert){
            RigheMDN.valorizzaFatturati(Trigger.new, null);
            RigheMDN.checkRigaFromOliCliente(Trigger.new); //BICSWITCHON POC3 segno le righe mdn generate da una oli lavoro con fidelizzazione da oli cliente
            //RigheMDN.verificaScontiGG(Trigger.new); //BICSWITCHON, aggiunto ricalcolo GG anche per EXTRASCONTO
            //RigheMDN.valorizzaVendutoOli(Trigger.new, Trigger.oldMap); //BICSWITCHON POC4 calcolo venduto: popolo sulle opportunitylineitem che hanno generato le righe mdn il valore del venduto
        }
        if(Trigger.isUpdate && VariabiliStatiche.runTriggerRigheMDN){
            RigheMDN.valorizzaFatturati(Trigger.new, Trigger.oldMap);
            //RigheMDN.valorizzaVendutoOli(Trigger.new, Trigger.oldMap); //BICSWITCHON POC4 calcolo venduto: popolo sulle opportunitylineitem che hanno generato le righe mdn il valore del venduto
        }
    }
}