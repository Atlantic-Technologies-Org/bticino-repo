/**
*   Autore:         Andrea Borsani
*   Data creazione: 03/08/2012
*   Descrizione:    Trigger generale che a seconda degli eventi invoca
*                   il metodo appropriato
*
*   Batch size:     200 record 
*
**/
trigger Offerta on Z_Offerta__c (before insert,before update,after insert,after update, before delete) {

    if(!VariabiliStatiche.skipForNegoziazione && !VariabiliStatiche.skipForUpdateNegoziazione && !VariabiliStatiche.skipForReopen) {
        if (Trigger.isBefore) {
            if (Trigger.isInsert) {
                Offerta.ListinoRR_Attivo(Trigger.new);
                Offerta.GestioneVarianti(Trigger.new);//01/09/2015:ABorsani:gestione varianti
                Offerta.valorizzaNomeUnivoco(Trigger.new, null);

            }
            if (Trigger.isUpdate) {

                if(!VariabiliStatiche.skipForReopen){
                    Offerta.verificaProfiloMKT(Trigger.new, Trigger.oldMap); //BICSWT-950 20211007
                    Offerta.valorizzaNomeUnivoco(Trigger.new, Trigger.oldMap);
                    Offerta.StatoRichQuadriCorso(Trigger.new);//17/03/2014:ABorsani: aggiunto metodo
                    Offerta.statoRichiestaQuadriDopoRevisione(Trigger.new, Trigger.oldMap); //03/03/2020 LaTrap: BICSWT-792
                    Offerta.CodiceCertificato(Trigger.new, Trigger.oldMap);//18/06/2015:ABorsani: gestione campo codice certificato
                    Offerta.checkListino(Trigger.new, Trigger.oldMap);//11/11/2015:ABorsani:gestione revisione per recupero listino GG

                }

            }
            if (Trigger.isDelete) {
                Offerta.bloccaDelete(Trigger.Old);
            }
        }
        if (Trigger.isAfter) {
            if (Trigger.isInsert) {
                Offerta.gestisciNegoziazioneAutomatica(Trigger.new);
                //Offerta.valorizzaNomeUnivoco(Trigger.new, null);
            }
            if (Trigger.isUpdate) {
                //Offerta.skipTriggers(Trigger.new, Trigger.oldMap);
                Offerta.ricalcolaNegoziazione(Trigger.new, Trigger.oldMap);//20190319 LaTrap: per alcuni cambi stato ricalcolo la neogoziazione delle OLI
                //Offerta.PrezzoCommercialeRighe(Trigger.new, Trigger.oldMap);//26/11/2012:ABorsani: qualora l'offerta passa nello stato "In Offerta", sulle righe dell'offerta popolare automaticamente il prezzo commerciale con il prezzo di vendita
                if(!VariabiliStatiche.skipForReopen){

                    Offerta.checkApprovazioneRichiestaQuadri(Trigger.new, Trigger.oldMap);//06/09/2013:ABorsani: controlla la compilazione dei campi su offerta e quadri,
                    //Offerta.gestisciNegoziazioneAutomatica(Trigger.new, Trigger.oldMap); spostato direttamente nel ws

                    Offerta.deleteRichiestaQuadriValues(Trigger.new, Trigger.oldMap); //03/03/2020 LaTrap: BICSWT-792
                }
                //Offerta.inviaRichiestaQuadri(Trigger.new, Trigger.oldMap);  //BICSWT-1213 - 18/12/2021
            }
        }
    }


}