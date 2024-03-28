/**
*   Autore:         Andrea Borsani
*   Data creazione: 28/09/2015
*   Descrizione:    Genera un Accordo My Home ready partendo dal
*                   Clienti Coinvolti, presente sul Lavoro
*
*   Modifica:
*   Classe di Test: Test_AccordiMHR
**/
public class AccordoMHR_CreaDaCliCoinv {

    String idCC, idLv, msgErr;
    public Z_AccordoMHR__c accMHR;

    public boolean isError  {get; set;}

    public AccordoMHR_CreaDaCliCoinv(){

        Map<String, String> mapParams = ApexPages.currentPage().getParameters();

        String idCc = mapParams.get('idCc');
        idLv        = mapParams.get('idLv');
        isError     = false;
        msgErr      = '';

        if(String.isNotBlank(idCc) && String.isNotBlank(idLv)){

            // Controllo se Progetto ha un AS attivo
            List<Z_AccordoMHR__c> lAccMhr = [Select id, Name, Z_Progetto__r.Name
                                                  from Z_AccordoMHR__c
                                                 where Z_Progetto__c =: idLv];

            //if(lAccMhr.isEmpty()){

                // Carico il cliente Coinvolto
                List<Z_Clienti_Coinvolti__c> vClienteCoinv = [Select id, Name, Z_Ruolo_Cliente__c,
                                                                     Z_Account__c,
                                                                     Z_Progetto__c,
                                                                     Z_Progetto__r.Z_Mercato__c,
                                                                     Z_Progetto__r.Z_Settore_di_Mercato__c,
                                                                     Z_Progetto__r.Z_Indirizzo__c,
                                                                     Z_Progetto__r.Z_Citta__c,
                                                                     Z_Progetto__r.Z_CAP__c,
                                                                     Z_Progetto__r.Z_Provincia__c,
                                                                     Z_Progetto__r.Z_Nazione__c,
                                                                     Z_Progetto__r.Z_Totale_Potenziale_Gruppo__c,
                                                                     Z_Progetto__r.AnnoUltimoOrdine__c,
                                                                     Z_Progetto__r.Z_Tipo_di_Opportunita__c,
                                                                     Z_Progetto__r.Z_Numero_Unit__c, 
                                                                     Z_Progetto__r.UnitaNonInMHR__c, //Roberto 02/12/2019
                                                                     Z_Progetto__r.DataConsPrevAbitazioni__c,
                                                                     Z_Progetto__r.Z_Dim_Cantiere__c,
                                                                     Z_Progetto__r.Z_Dim_Val_Cantiere__c,
                                                                     Z_Progetto__r.Trimestre_primo_ordine__c,
                                                                     Z_Progetto__r.TrimestreUltimoOrdine__c
                                                                from Z_Clienti_Coinvolti__c
                                                               where id=: idCc];


                if(!vClienteCoinv.isEmpty()) {

                    Z_Clienti_Coinvolti__c clienteCC = vClienteCoinv[0];

                    // Roberto 15/01/2019 per abilitazione nuovi ruoli clienti
                    // VIsto che la creazione può essere fatta solo dai clienti cinvolti con icona visualizzata
                    // in base al ruolo cliente, questo test è superfluo
                    //if(clienteCC.Z_Ruolo_Cliente__c==Cost.RUOLO_CLIENTE_IMMOBILIARE){
                    //    isError = true;
                    //    msgErr +='Il ruolo del cliente coinvolto deve essere ['+Cost.RUOLO_CLIENTE_IMMOBILIARE+']';
                    //}
                    // Modifica Roberto 13/01/2017
                    // Se non c'è errore sulla tipologia del cliente, controllo il numero unità immobiliari

                    // ROberto 16/1/2019 Verifica obbgligatorietà Data Prevista Consegna DataConsPrevAbitazioni__c
                    if( clienteCC.Z_Progetto__r.DataConsPrevAbitazioni__c == null ){
                        isError = true;
                        msgErr +='La Data di Prevista Consegna Abitazione deve essere valorizzata. ';
                    }
					// Roberto 02/12/2019
                    //if (!isError && ( (clienteCC.Z_Progetto__r.Z_Numero_Unit__c  <= 0 || clienteCC.Z_Progetto__r.Z_Numero_Unit__c == null)))  {
                    //   isError = true;
                    //   msgErr +='Il Numero Unità abitative deve essere valorizzato. ';
                    //}
                    if (!isError && ( (clienteCC.Z_Progetto__r.UnitaNonInMHR__c  <= 0 || clienteCC.Z_Progetto__r.UnitaNonInMHR__c == null)))  {
                       isError = true;
                       msgErr +='Il Numero Unità abitative deve essere valorizzato, oppure tutte le unità sono coinvolte in uno o più accordi esistenti. ';
                    }

                    // Roberto 16/01/2019 : corretto per togliere il controllo sul tipo CANTIERE
                    //if (!isError) {
                        // Verifica Numero Unità Immobiliari
                    //    if (clienteCC.Z_Progetto__r.Z_Tipo_di_Opportunita__c != ProjectUtilities.tipoProgettoCant ) {
                    //        isError = (clienteCC.Z_Progetto__r.Z_Numero_Unit__c  <= 0 || clienteCC.Z_Progetto__r.Z_Numero_Unit__c == null);
                    //    } else {
                    //        isError = true;
                    //        if (clienteCC.Z_Progetto__r.Z_Dim_Cantiere__c == ProjectUtilities.tipoDimensione )
                    //            isError = ( clienteCC.Z_Progetto__r.Z_Dim_Val_Cantiere__c <= 0 || clienteCC.Z_Progetto__r.Z_Dim_Val_Cantiere__c == null);
                    //    }
                    //}

                    // Modifica Roberto 13/01/2017
                    // Se non c'è errore sulle unità immobiliari, controllo la data di Prevista chiusura solo per le un
                    // Controllo Data Prevista Chiusura solo per tipo Opportunità <> CANTIERE
                    if (!isError && (clienteCC.Z_Progetto__r.Z_Tipo_di_Opportunita__c != ProjectUtilities.tipoProgettoCant) ) {

                       //integer dtChiusLav = integer.valueof(clienteCC.Z_Progetto__r.AnnoUltimoOrdine__c);

                        // Roberto 23/1/2019 
                        // Controllo la Data di Prevista consegna abitazoni
                        //integer aPrevC = (dtChiusLav!=null? dtChiusLav:0);
                        integer aPrevC = clienteCC.Z_Progetto__r.DataConsPrevAbitazioni__c.Year();
                        integer annoCo = Date.today().Year();
                        //system.debug('BOBH2O***** anno PrevConsAbitazioni:' + aPrevC);
                        //system.debug('BOBH2O***** anno corrente:' + annoCo);

                        if (aPrevC < annoCo) {
                            //system.debug('AAAAA - Anno NON CORRETTO');
                            isError = true;
                            msgErr  += '['+Z_Progetto__c.TrimestreUltimoOrdine__c.getDescribe().getLabel()+'] antecendete rispetto data odierna o non specificata sul lavoro';
                        }
                    }
                    //else {
                    //    msgErr +='Deve essere specificato il numero di Unità Immobiliare se si tratta di un Progetto o definito il tipo di dimensione e il suo valore se il tipo Opportunità è Cantiere';
                    //}

                    if (!isError) {
                        clienteCC = vClienteCoinv[0];

                        // Creao l'accordo
                        accMHR = new Z_AccordoMHR__c( Z_Account__c  = clienteCC.Z_Account__c,
                                                      Z_Progetto__c = clienteCC.Z_Progetto__c,
                                                      Z_Stato__c    = Util_AccordoMHR.STAGE_Bozza,
                                                      Z_In_Trattativa__c = true ) ;
                    } else{

                        isError = true;
                        systemMessage.messageWarning('Non è possibile creare accordo in ragione dei seguenti motivi: ' + msgErr );
                    }
                } //if(!vClienteCoinv.isEmpty())
            /*} else{

                isError = true;
                systemMessage.messageWarning('Accordo MHR già presente per il lavoro: ' + lAccMhr[0].Z_Progetto__r.Name);
            } *///else if(lAccStudio.isEmpty())
        } //if(String.isNotBlank(idCc) && String.isNotBlank(idLv))

    }

    public PageReference insertAccordo(){

        PageReference retPage;

        try{
                if(accMHR != null) {

                    insert accMHR;
                    retPage = new PageReference('/apex/AccordoMHR_Dettaglio?id='+accMHR.Id);
                }

        }catch(Exception e){

            isError = true;
            SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
        }

        return retPage;
    }


    public PageReference back(){

        return new PageReference('/'+ idLv);
    }

}