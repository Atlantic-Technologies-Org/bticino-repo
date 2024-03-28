/**
*   Autore:         Andrea Borsani
*   Data creazione: 19/10/2012
*   Descrizione:    Trigger che gestisce tutti gli eventi per entità Progetto
*   Batch size:     200 record
*	Test Class:		Test_Progetto
**/
trigger Progetto on Z_Progetto__c (before insert, before update, before delete, after insert, after update, after delete, after undelete) {

    Boolean isInsert    = Trigger.isInsert,
            isUpdate    = Trigger.isUpdate,
            isDelete    = Trigger.isDelete,
            isAfter     = Trigger.isAfter,
            isBefore    = Trigger.isBefore;

    if(isInsert){
        if(isBefore){
            Progetto.valorizzaNomeNormalizzato(Trigger.new, null);
            // Roberto 21/11/2018 - Commento chiamata Deduplica BICSWITH-68
            //Progetto.deduplica(Trigger.new, trigger.oldMap);
            //MMARINELLI 20191114 Cambiata la funzione in creaRecordPotenziale
            //Progetto.suddividiPotenziale(Trigger.new, trigger.oldMap);
            // Roberto 20181115 Calcola il titolare vertical se PRG inserito dal FTCMKT

            //Progetto.normalizzaNome(Trigger.new, Trigger.oldMap, true);
            //Progetto.SetTitolareVertical(Trigger.new, trigger.oldMap); commentato metodo, sostituito da projectLeader4Vertical ftrapani 20190104
            progetto.verificaAggiudicatari(Trigger.new, null);
        }

        if(isAfter){
            Progetto.creaRecordPotenziale(Trigger.new, null);
            Progetto.projectLeader4Vertical(Trigger.new);

            //LaTrap Bicswt-701
            Progetto.UpdateOpty(Trigger.new, null);

            if(VariabiliStatiche.runCreaLavoroRichPrev){
                // Roberto 21/11/2018 come da BICSWITH-68
                // Progetto.SendMailNewLavoroRichPrev(Trigger.new);
            }


            // Roberto 21/11/2018 - BICSWITCH-68
            // Progetto.CreaTeamAzione(Trigger.new, trigger.oldMap);

        }
    }

    if(isUpdate){
        system.debug('SLantini Update');
        if(isBefore){
            system.debug('SLantini Update Before');
            system.debug('SLantini Update after:'+ trigger.new[0].Z_AreaCompetenza__c);
            // Roberto 21/11/2018 - Commento chiamata Deduplica BICSWITH-68
            //Progetto.deduplica(Trigger.new, trigger.oldMap);
            //MMARINELLI 20191114 Cambiata la funzione in creaRecordPotenziale
            //Progetto.suddividiPotenziale(Trigger.new, trigger.oldMap);

            //Trigger che lascia un post sui progetti inattivi da una settimana (basandosi sui campi e i record figli), menzionando gli utenti
            //  nel team azione, e toglie il follow degli utenti quando il progetto diventa chiuso
            // Roberto 21/11/2018 - Commento chiamata InactivityNotification BICSWITH-68
            // Progetto.InactivityNotification(Trigger.new, Trigger.oldMap);
            Progetto.valorizzaNomeNormalizzato(Trigger.new, Trigger.oldMap);
            //Progetto.normalizzaNome(Trigger.new, Trigger.oldMap, false);
            Progetto.Unfollow(Trigger.new, Trigger.oldMap);
            Progetto.gestisciCC(Trigger.new, Trigger.oldMap);
            progetto.verificaAggiudicatari(Trigger.new, Trigger.oldMap);
            system.debug('before XXXTrigger.new ' + Trigger.new + ' Trigger.old ' + Trigger.old);
            //SLantini::BICSWT-1471 Progetto - Nuovi campi per misura prescrizione 
            Progetto.handlerAttivitaPrescrizioneTerminata(Trigger.new, Trigger.oldMap);
        }

        if(isAfter){
            system.debug('SLantini Update after');
            system.debug('SLantini Update after:'+ trigger.new[0].Z_AreaCompetenza__c);
            if(!VariabiliStatiche.runSuddividiPotenziale){
                Progetto.creaRecordPotenziale(Trigger.new, trigger.oldMap);
            }
            //ftrapani 20181128: spostato trigger Progetto_AU_Calcola_Region_di_Competenza_Progetto
            Progetto.calcolaAreaCompetenza(Trigger.new);
            system.debug('after XXXTrigger.new ' + Trigger.new + ' Trigger.old ' + Trigger.old);

            //LaTrap Bicswt-701
            Progetto.UpdateOpty(Trigger.new, trigger.oldMap);
            //MMARINELLI Bicswt-1126
            Progetto.updateClienteCoinvolto(Trigger.new, trigger.oldMap);
        }
    }

    if(isDelete){
        if(isBefore){
            //ftrapani 20181127 : spostato trigger Progetto_BD_Abilita_Canc_in_Aggiudicata_e_Esecuzione
            Progetto.abilitaCancAggiudicataEsecuzione(Trigger.Old);
        }
    }
}