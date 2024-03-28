/**
*	Autore:			Andrea Borsani
*	Data creazione: 16/10/2018
*	Descrizione:	Gestisce tutti gli eventi relativi agli Account
*
**/
trigger Account on Account (after delete, after insert, after update, before delete, after undelete, before insert, before update) {
    System.debug('######@ trigger Account');

    /* CHIAMATA AL PACCHETTO GESTITO Declarative Lookup Rollup Summaries Tool package (dlrs)
    * PER LA ROLLUP NUMERO CONTRATTI SULL'ACCOUNT
    * CLASSE DI TEST: dlrs_AccountTest*/
    dlrs.RollupService.triggerHandler();

    if (gestioneParcoUtenti.isRunParcoClienti()) return;

    if (Trigger.isBefore) {
        if (!Trigger.isDelete) {
            AccountHandler.checkFaseWEA(Trigger.new, Trigger.oldMap);
        }
        //BICSWT-998
        if (Trigger.isInsert) {
            AccountHandler.setDefaultSediInvio(Trigger.new);

            //09//16/2021:RChinnici: added for BICSWT-1234, deve funzionare anche in insert
            AccountHandler.checkRiferimentoCodifica(Trigger.new);
            //

            //15/12/2022::SLantini::BICSWT-1384 CLIENTE - Alla creazione da parte di FTC la titolarità deve andare al RVM del territorio
            //MMARINELLI 20231018 BICSWT-1446 - CREAZIONE CLIENTE - GESTIONE spostata in Account_AI_Deduplica per fare altre logiche INIZIO
            //AccountHandler.riassegnazioneAccountFTC2RVM(Trigger.new, Trigger.oldMap);
            //MMARINELLI 20231018 BICSWT-1446 - CREAZIONE CLIENTE - GESTIONE spostata in Account_AI_Deduplica per fare altre logiche FINE
            //

        } else if (Trigger.isUpdate) {
          //24/2/2021 Roberto
          AccountUtilities.setRegion(Trigger.new[0]);

          //09//11/2021:RChinnici: added for BICSWT-1234 
          AccountHandler.checkWeaAct(Trigger.new, Trigger.oldMap);
          //

        }

    } else if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            AccountHandler.checkAreaAmm(Trigger.new, Trigger.oldMap);
            

        } else if (Trigger.isUpdate) {
            AccountHandler.checkAreaAmm(Trigger.new, Trigger.oldMap);

            //16/10/2018:ABorsani:spostato da trigger Account_AU_KYC_Check
            AccountHandler.checkAccountKYC(Trigger.new, Trigger.oldMap);
            //

            //29/04/2021:ABorsani:added for Know Your Business Partner
            AccountHandler.InactivateContacts(Trigger.new, Trigger.oldMap);
            //

            //03/08/2022:ABorsani:spostato dal trigger Account_AU_WEA_Update_Dest
            AccountHandler.Account_AU_WEA_Update_Dest(Trigger.new, Trigger.oldMap);
            //
            
            //23/09/2022:ABorsani:aggiunto per BICSWT-1354 WEA - NUOVA DUE DILIGENCE
            AccountHandler.checkDafIntroApproval(Trigger.new, Trigger.oldMap);
            //
    
            //05/10/2022:ABorsani:aggiunto per BICSWT-1354 WEA - NUOVA DUE DILIGENCE
            AccountHandler.checkWeaAccChangeName(Trigger.new, Trigger.oldMap);
            //
        }
    }


}